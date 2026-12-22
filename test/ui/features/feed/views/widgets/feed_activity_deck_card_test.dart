import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/domain/models/feed_activity_deck_group.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_activity_card.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_activity_deck_card.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_deck_activity_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

FeedActivityItem _makeListItem({
  required int id,
  int userId = 1,
  String userName = 'animefan',
  int mediaId = 918,
  String mediaTitle = 'Gintama',
  MediaType mediaType = MediaType.anime,
  String statusText = 'watched episode',
  String? progressText,
  required int createdAt,
  int likeCount = 0,
  int replyCount = 0,
  bool isLiked = false,
}) {
  return FeedActivityItem(
    id: id,
    kind: FeedActivityKind.list,
    user: SocialUserSummary(id: userId, name: userName),
    createdAt: createdAt,
    likeCount: likeCount,
    isLiked: isLiked,
    replyCount: replyCount,
    statusText: statusText,
    progressText: progressText,
    media: Media(
      id: mediaId,
      type: mediaType,
      title: MediaTitle(userPreferred: mediaTitle),
    ),
  );
}

FeedActivityItem _makeTextItem({
  required int id,
  int userId = 1,
  String userName = 'animefan',
  required int createdAt,
  String text = 'Bom anime!',
}) {
  return FeedActivityItem(
    id: id,
    kind: FeedActivityKind.text,
    user: SocialUserSummary(id: userId, name: userName),
    createdAt: createdAt,
    likeCount: 0,
    isLiked: false,
    replyCount: 0,
    text: text,
  );
}

Widget _wrapTest({
  required Widget child,
  double width = 360,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 800),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  final now = DateTime.fromMillisecondsSinceEpoch(
    1796995597 * 1000,
    isUtc: true,
  ).toLocal();
  final ts12d =
      now.subtract(const Duration(days: 12)).millisecondsSinceEpoch ~/ 1000;
  final ts13d =
      now.subtract(const Duration(days: 13)).millisecondsSinceEpoch ~/ 1000;
  final ts14d =
      now.subtract(const Duration(days: 14)).millisecondsSinceEpoch ~/ 1000;

  group('FeedActivityDeckGroup.groupConsecutive', () {
    test(
      'groups consecutive anime episodes by same user + media with range and social totals',
      () {
        final items = [
          _makeListItem(
            id: 26,
            progressText: '26',
            createdAt: ts12d,
            likeCount: 1,
          ),
          _makeListItem(
            id: 25,
            progressText: '25',
            createdAt: ts12d,
            replyCount: 2,
          ),
          _makeListItem(
            id: 24,
            progressText: '24',
            createdAt: ts13d,
            likeCount: 2,
            isLiked: true,
          ),
          _makeListItem(id: 23, progressText: '23', createdAt: ts14d),
        ];

        final groups = FeedActivityDeckGroup.groupConsecutive(items);

        expect(groups, hasLength(1));
        final deck = groups.first;
        expect(deck.isDeck, isTrue);
        expect(deck.count, 4);
        expect(deck.summaryPrefix(ptL10n), 'Assistiu eps. 23 – 26 de ');
        expect(deck.totalLikes, 3);
        expect(deck.totalReplies, 2);
        expect(deck.anyLiked, isTrue);
      },
    );

    test('parses multi-episode range strings and manga chapters cleanly', () {
      final animeItems = [
        _makeListItem(id: 1, progressText: '26', createdAt: ts12d),
        _makeListItem(id: 2, progressText: '23 - 25', createdAt: ts13d),
      ];
      final animeDeck = FeedActivityDeckGroup.groupConsecutive(
        animeItems,
      ).first;
      expect(animeDeck.summaryPrefix(ptL10n), 'Assistiu eps. 23 – 26 de ');

      final mangaItems = [
        _makeListItem(
          id: 10,
          mediaId: 3001,
          mediaTitle: 'Vagabond',
          mediaType: MediaType.manga,
          statusText: 'read chapter',
          progressText: '12',
          createdAt: ts12d,
        ),
        _makeListItem(
          id: 11,
          mediaId: 3001,
          mediaTitle: 'Vagabond',
          mediaType: MediaType.manga,
          statusText: 'read chapter',
          progressText: '10 - 11',
          createdAt: ts13d,
        ),
      ];
      final mangaDeck = FeedActivityDeckGroup.groupConsecutive(
        mangaItems,
      ).first;
      expect(mangaDeck.summaryPrefix(ptL10n), 'Leu caps. 10 – 12 de ');
    });

    test(
      'does not merge across different users, different media, or text posts',
      () {
        final items = [
          _makeListItem(id: 1, progressText: '26', createdAt: ts12d),
          _makeListItem(id: 2, progressText: '25', createdAt: ts12d),
          _makeTextItem(id: 3, createdAt: ts13d),
          _makeListItem(id: 4, progressText: '24', createdAt: ts13d),
          _makeListItem(
            id: 5,
            userId: 2,
            userName: 'other',
            progressText: '24',
            createdAt: ts13d,
          ),
          _makeListItem(
            id: 6,
            userId: 2,
            userName: 'other',
            mediaId: 999,
            progressText: '1',
            createdAt: ts14d,
          ),
        ];

        final groups = FeedActivityDeckGroup.groupConsecutive(items);
        expect(groups.map((g) => g.count).toList(), [2, 1, 1, 1, 1]);
        expect(groups.first.isDeck, isTrue);
        expect(groups[1].isDeck, isFalse);
      },
    );

    test('keeps different kinds of activity of one title apart', () {
      final items = [
        _makeListItem(id: 1, statusText: 'completed', createdAt: ts12d),
        _makeListItem(id: 2, progressText: '12', createdAt: ts13d),
      ];
      final groups = FeedActivityDeckGroup.groupConsecutive(items);
      expect(groups.map((g) => g.summaryPrefix(ptL10n)), [
        'Completou ',
        'Assistiu ep. 12 de ',
      ]);
    });
  });

  group('FeedActivityDeckGroup.groupForFeed', () {
    FeedActivityItem update(int id, int mediaId, {int user = 1, int? at}) =>
        _makeListItem(
          id: id,
          userId: user,
          mediaId: mediaId,
          progressText: '$id',
          createdAt: at ?? ts12d,
        );

    List<int> counts(List<FeedActivityItem> items) => [
      for (final g in FeedActivityDeckGroup.groupForFeed(items)) g.count,
    ];

    test('joins three or more titles of one user, one entry per title', () {
      final groups = FeedActivityDeckGroup.groupForFeed([
        update(5, 10),
        update(4, 10),
        update(3, 20),
        update(2, 30),
        update(1, 10),
      ]);
      expect(groups, hasLength(1));
      expect(groups.single.isMultiTitle, isTrue);
      expect(groups.single.titles.map((t) => t.count), [3, 1, 1]);
    });

    test('keeps one or two titles as separate cards', () {
      expect(counts([update(3, 10), update(2, 10), update(1, 20)]), [2, 1]);
    });

    test('never joins planning with watching', () {
      final planned = [
        for (var m = 1; m <= 3; m++)
          _makeListItem(
            id: 10 + m,
            mediaId: m,
            statusText: 'plans to watch',
            createdAt: ts12d,
          ),
      ];
      final groups = FeedActivityDeckGroup.groupForFeed([
        ...planned,
        update(3, 4),
        update(2, 5),
        update(1, 6),
      ]);
      expect(groups.map((g) => g.titlesPrefix(ptL10n)), [
        'Planeja ver ',
        'Assistiu episódios de ',
      ]);
    });

    test('stops at another user, a text post or past a day', () {
      // Each a day or less from the next, but not all within one.
      expect(
        counts([
          update(3, 1, at: ts12d),
          update(2, 2, at: ts13d),
          update(1, 3, at: ts14d),
        ]),
        [1, 1, 1],
      );
      expect(
        counts([
          update(9, 1),
          update(8, 2),
          update(7, 3, user: 2),
          update(6, 4),
          _makeTextItem(id: 5, createdAt: ts12d),
          update(4, 5),
          update(3, 6),
          update(2, 7, at: ts14d),
        ]),
        List.filled(8, 1),
      );
    });
  });

  group('FeedActivityDeckCard', () {
    late FeedActivityDeckGroup deck;

    setUp(() {
      deck = FeedActivityDeckGroup.groupConsecutive([
        _makeListItem(id: 26, progressText: '26', createdAt: ts12d),
        _makeListItem(
          id: 25,
          progressText: '25',
          createdAt: ts12d,
          replyCount: 2,
        ),
        _makeListItem(
          id: 24,
          progressText: '24',
          createdAt: ts13d,
          likeCount: 3,
          isLiked: true,
        ),
        _makeListItem(id: 23, progressText: '23', createdAt: ts14d),
      ]).first;
    });

    Future<void> pumpDeck(
      WidgetTester tester, {
      ValueChanged<FeedActivityItem>? onLike,
      ValueChanged<FeedActivityItem>? onOpen,
    }) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var expanded = false;
      await tester.pumpWidget(
        _wrapTest(
          textScale: 1.6,
          child: StatefulBuilder(
            builder: (context, setState) => FeedActivityDeckCard(
              group: deck,
              isExpanded: expanded,
              now: now,
              onToggleExpand: () => setState(() => expanded = !expanded),
              onTapMedia: (_) {},
              onToggleLike: onLike ?? (_) {},
              onTapCard: onOpen ?? (_) {},
              onTapComment: onOpen ?? (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'closed deck shows the +N hint, summary, time range and totals at 1.6x',
      (tester) async {
        await pumpDeck(tester);

        expect(tester.takeException(), isNull);
        expect(find.text('+3'), findsOneWidget);
        expect(find.text('Watched eps. 23 – 26 of Gintama'), findsOneWidget);
        expect(find.text('12–14d ago'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        expect(find.text('3'), findsOneWidget);
        expect(find.byType(FeedDeckActivityRow), findsNothing);
        expect(find.byType(FeedActivityCard), findsNothing);
      },
    );

    testWidgets('several titles open into one row per title', (tester) async {
      deck = FeedActivityDeckGroup.groupForFeed([
        _makeListItem(id: 9, progressText: '42', createdAt: ts12d),
        _makeListItem(id: 8, progressText: '41', createdAt: ts12d),
        for (var m = 1; m <= 3; m++)
          _makeListItem(
            id: m,
            mediaId: m,
            mediaTitle: 'Title $m',
            progressText: '12',
            createdAt: ts12d,
          ),
      ]).single;
      int? opened;
      await pumpDeck(tester, onOpen: (item) => opened = item.id);

      expect(tester.takeException(), isNull);
      expect(find.text('Watched episodes of 4 anime'), findsOneWidget);
      expect(find.text('Gintama, Title 1 and 2 more'), findsOneWidget);
      // Already in the summary.
      expect(find.text('+3'), findsNothing);
      // The covers take the card's height, they don't set it.
      expect(
        tester.getSize(find.byType(FeedActivityDeckCard)).height,
        lessThan(330),
      );
      // Nobody reacted: no zeros.
      expect(find.text('0'), findsNothing);

      await tester.tap(find.byIcon(AppIcons.chevronDown));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(FeedDeckActivityRow), findsNWidgets(4));
      expect(find.textContaining('Ep. 41 – 42'), findsOneWidget);

      await tester.tap(find.text('Title 2'));
      expect(opened, 2);
    });

    testWidgets('opens into rows under the same header', (tester) async {
      int? liked;
      int? opened;
      await pumpDeck(
        tester,
        onLike: (item) => liked = item.id,
        onOpen: (item) => opened = item.id,
      );

      await tester.tap(find.text('+3'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(FeedDeckActivityRow), findsNWidgets(4));
      expect(find.text('Watched eps. 23 – 26 of Gintama'), findsOneWidget);
      // Short of the bottom-collapse threshold: the header chevron closes it.
      expect(find.text('Collapse'), findsNothing);

      await tester.tap(find.byIcon(AppIcons.heart).last);
      await tester.pump();
      expect(liked, 24);

      await tester.tap(find.textContaining('Ep. 26'));
      await tester.pump();
      expect(opened, 26);

      await tester.tap(find.byIcon(AppIcons.chevronDown));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(FeedDeckActivityRow), findsNothing);
      expect(find.text('+3'), findsOneWidget);
    });
  });
}

final AppLocalizations ptL10n = lookupAppLocalizations(const Locale('pt'));
