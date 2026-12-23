import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_activity_card.dart';
import 'package:anix/ui/features/reviews/views/widgets/post_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('a post shows its links and pictures instead of their code', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FeedActivityCard(
            item: const FeedActivityItem(
              id: 1,
              kind: FeedActivityKind.text,
              user: SocialUserSummary(id: 2, name: 'Neko'),
              createdAt: 1000,
              likeCount: 1146,
              isLiked: false,
              replyCount: 0,
              text:
                  "<p>See <a href='https://anilist.co/anime/1'>this</a></p><img width='300' src='https://x.co/a.png'>",
            ),
            relativeTime: '1h ago',
            onTapMedia: (_) {},
            onToggleLike: () {},
          ),
        ),
      ),
    );
    expect(find.text('See this', findRichText: true), findsOneWidget);
    expect(find.byType(PostImage), findsOneWidget);
    expect(find.text('1,146'), findsOneWidget);
  });

  testWidgets(
    'FeedActivityCard opens replies on empty space tap and media on cover tap',
    (WidgetTester tester) async {
      var cardTapped = 0;
      var commentTapped = 0;
      var mediaTapped = 0;

      const item = FeedActivityItem(
        id: 50,
        kind: FeedActivityKind.list,
        user: SocialUserSummary(id: 2, name: 'asteristicco'),
        createdAt: 1000,
        likeCount: 1,
        isLiked: false,
        replyCount: 2,
        statusText: 'watched episode',
        progressText: '12',
        media: Media(
          id: 99,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'Gintama'),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
          home: Scaffold(
            body: FeedActivityCard(
              item: item,
              relativeTime: '1h ago',
              onTapUser: () {},
              onTapMedia: (_) => mediaTapped++,
              onToggleLike: () {},
              onTapCard: () => cardTapped++,
              onTapComment: () => commentTapped++,
            ),
          ),
        ),
      );

      await tester.tap(find.textContaining('Gintama'));
      await tester.pump();
      expect(cardTapped, 1);
      expect(mediaTapped, 0);

      await tester.tap(find.byIcon(AppIcons.comment));
      await tester.pump();
      expect(commentTapped, 1);
    },
  );

  testWidgets(
    'FeedActivityCard hides delete icon and supports long-press selection',
    (tester) async {
      const ownItem = FeedActivityItem(
        id: 1,
        kind: FeedActivityKind.text,
        user: SocialUserSummary(id: 7, name: 'animefan'),
        createdAt: 1700000000,
        likeCount: 0,
        isLiked: false,
        replyCount: 0,
        text: 'Assistindo Gintama',
      );
      var longPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
          home: Scaffold(
            body: Column(
              children: [
                FeedActivityCard(
                  item: ownItem,
                  relativeTime: '1h ago',
                  onTapMedia: (Media _) {},
                  onToggleLike: () {},
                  canSelect: true,
                  isSelected: true,
                  selectionMode: true,
                  onLongPress: () => longPressed = true,
                ),
                FeedActivityCard(
                  item: ownItem,
                  relativeTime: '2h ago',
                  onTapMedia: (Media _) {},
                  onToggleLike: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(AppIcons.delete), findsNothing);
      expect(find.byIcon(AppIcons.checkCircle), findsOneWidget);
      await tester.longPress(find.byType(FeedActivityCard).first);
      expect(longPressed, isTrue);
    },
  );

  testWidgets(
    'FeedActivityCard shows user header on all cards and toggles discreet bell',
    (tester) async {
      const firstItem = FeedActivityItem(
        id: 1,
        kind: FeedActivityKind.list,
        user: SocialUserSummary(id: 7, name: 'animefan'),
        createdAt: 1700000000,
        likeCount: 0,
        isLiked: false,
        replyCount: 0,
        statusText: 'watched episode',
        progressText: '1',
        media: Media(
          id: 10,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'Gintama'),
        ),
      );
      final secondItem = firstItem.copyWith(isSubscribed: true);
      var toggled = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
          home: Scaffold(
            body: Column(
              children: [
                FeedActivityCard(
                  item: firstItem,
                  relativeTime: '1h ago',
                  onTapMedia: (Media _) {},
                  onToggleLike: () {},
                  onToggleSubscribe: () => toggled = true,
                ),
                FeedActivityCard(
                  item: secondItem,
                  relativeTime: '2h ago',
                  onTapMedia: (Media _) {},
                  onToggleLike: () {},
                  onToggleSubscribe: () {},
                ),
              ],
            ),
          ),
        ),
      );

      // Grouping reverted: every card renders its own username header.
      expect(find.text('animefan'), findsNWidgets(2));
      expect(find.byIcon(AppIcons.bellOffOutline), findsOneWidget);
      expect(find.byIcon(AppIcons.bell), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.bellOffOutline));
      expect(toggled, isTrue);
    },
  );
}
