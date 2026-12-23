import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_view.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_forum_repository.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';

final _json = <String, dynamic>{
  'id': 50,
  'type': 'ANIME',
  'title': {'userPreferred': 'Frieren'},
  'description': 'word ' * 300,
  'genres': ['Fantasy'],
  'popularity': 510324,
  'favourites': 58982,
  'tags': [
    for (var i = 0; i < 8; i++) {'name': 'Tag $i', 'rank': 90 - i},
    {'name': 'Twist', 'rank': 99, 'isMediaSpoiler': true},
  ],
  'rankings': [
    {'rank': 1, 'type': 'RATED', 'allTime': true},
    {'rank': 50, 'type': 'POPULAR', 'allTime': true},
    {'rank': 2, 'type': 'POPULAR', 'allTime': false, 'year': 2023},
  ],
  'stats': {
    'scoreDistribution': [
      {'score': 10, 'amount': 1},
      {'score': 90, 'amount': 73100},
      {'score': 100, 'amount': 109382},
    ],
    'statusDistribution': [
      {'status': 'COMPLETED', 'amount': 316213},
      {'status': 'PLANNING', 'amount': 96884},
    ],
  },
  'characters': {
    'edges': [
      for (var i = 0; i < 5; i++)
        {
          'node': {
            'id': i,
            'name': {'full': 'Character $i'},
          },
        },
    ],
  },
};

class _DetailsRepository extends RaceFakeMediaRepository {
  _DetailsRepository(this.json);
  final Map<String, dynamic> json;

  @override
  Future<Media> getMediaDetails(
    int mediaId, {
    bool forceRefresh = false,
  }) async => Media.fromJson(json);
}

Future<void> _pump(
  WidgetTester tester,
  Map<String, dynamic> json, {
  double textScale = 1,
  double height = 844,
  ForumRepository? forum,
}) async {
  tester.view.physicalSize = Size(390, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final mediaRepo = _DetailsRepository(json);
  final userRepo = RaceFakeUserRepository(mediaRepo);
  final auth = AuthViewModel(
    authRepository: CountingAuthRepository(
      graphqlService: AniListGraphqlService(),
      storageService: AuthStorageService(),
    ),
    enableDeepLinks: false,
  );
  await auth.initialize();
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: MediaDetailView(
        viewModel: MediaDetailViewModel(
          mediaRepository: mediaRepo,
          userRepository: userRepo,
          forumRepository: forum,
          authViewModel: auth,
          initialMedia: Media.fromJson(const {
            'id': 50,
            'title': {'userPreferred': 'Frieren'},
          }),
        ),
        authViewModel: auth,
        myListViewModel: MyListViewModel(
          mediaRepository: mediaRepo,
          authViewModel: auth,
        ),
        profileViewModel: ProfileViewModel(
          userRepository: userRepo,
          authViewModel: auth,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _show(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows two rows of tags, then all, spoilers only when asked', (
    tester,
  ) async {
    await _pump(tester, _json);
    await _show(tester, 'See all (10)');
    expect(find.text('Genres and tags'), findsOneWidget);
    expect(find.text('Fantasy'), findsOneWidget);
    expect(find.textContaining('Tag 0'), findsOneWidget);
    expect(find.textContaining('Tag 7'), findsNothing);
    final tops = {
      for (final pill in find.textContaining(RegExp('Tag |Fantasy')).evaluate())
        tester.getRect(find.byWidget(pill.widget)).top,
    };
    expect(tops, hasLength(2));

    await Scrollable.ensureVisible(
      tester.element(find.text('See all (10)')),
      alignment: 0.4,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('See all (10)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tag 7'), findsOneWidget);
    expect(find.textContaining('Twist'), findsNothing);

    await tester.tap(find.text('Show 1 spoiler'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Twist'), findsOneWidget);
    // Apart from the others, under a title that says what they are.
    final title = tester.getRect(find.text('Spoilers'));
    expect(
      title.top,
      greaterThan(tester.getRect(find.textContaining('Tag 7')).bottom),
    );
    expect(
      tester.getRect(find.textContaining('Twist')).top,
      greaterThan(title.bottom),
    );
  });

  testWidgets('sideways rows reach the edges, in line with the text', (
    tester,
  ) async {
    await _pump(tester, _json);
    await _show(tester, 'Characters & Voices');
    final row = find.ancestor(
      of: find.text('Character 0'),
      matching: find.byType(ListView),
    );
    expect(tester.getRect(row).left, 0);
    expect(tester.getRect(row).right, 390);
    expect(
      tester.getRect(find.byType(MediaCharacterCard).first).left,
      tester.getRect(find.text('Characters & Voices')).left,
    );
  });

  testWidgets('writes the native title only when it is another', (
    tester,
  ) async {
    Map<String, dynamic> titled(String native) => {
      ..._json,
      'title': {'userPreferred': 'ONE PIECE', 'native': native},
    };
    await _pump(tester, titled('One Piece'));
    expect(find.text('One Piece'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, titled('ワンピース'));
    expect(find.text('ワンピース'), findsOneWidget);
  });

  testWidgets('Stats reads places, scores and lists', (tester) async {
    await _pump(tester, _json);
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Synopsis'), findsNothing);
    await _show(tester, '#50');
    expect(find.text('#1'), findsOneWidget);
    expect(find.text('59K'), findsOneWidget);

    await _show(tester, '60% of the scores');
    expect(find.text('Score 10'), findsOneWidget);
    await _show(tester, '77% of the lists');
    expect(find.text('316,213'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new tab starts at its top from deep down', (tester) async {
    await _pump(tester, _json, height: 480);
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    final before = position.pixels;

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(position.pixels, lessThan(before));
    final tabs = tester.getRect(find.text('Stats'));
    final ranking = tester.getRect(find.text('Ranking'));
    expect(ranking.top, greaterThan(tabs.bottom));
    expect(ranking.top - tabs.bottom, lessThan(60));

    // One with little to show leaves the bar where it was.
    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    expect(find.text('No reviews yet'), findsOneWidget);
    expect(tester.getRect(find.text('Stats')).top, tabs.top);
  });

  testWidgets('says when there are no stats nor community', (tester) async {
    await _pump(tester, {
      'id': 50,
      'title': {'userPreferred': 'Frieren'},
    });
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('No stats yet'), findsOneWidget);
    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    expect(find.text('No reviews yet'), findsOneWidget);
  });

  testWidgets('asks for discussions once Community opens', (tester) async {
    final forum = FakeForumRepository();
    await _pump(tester, _json, forum: forum, textScale: 1.6);
    expect(forum.asked, isEmpty);
    for (final tab in ['Community', 'Stats', 'Community']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
    }
    expect(forum.asked, hasLength(1));
    expect(find.text('Discussions'), findsOneWidget);
    expect(find.text('Thread 1'), findsOneWidget);
    expect(find.text('See all'), findsOneWidget);
    expect(find.text('No reviews yet'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('has no discussions in the Google Play build', (tester) async {
    final forum = FakeForumRepository(isAvailable: false);
    await _pump(tester, _json, forum: forum);
    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    expect(forum.asked, isEmpty);
    expect(find.text('Discussions'), findsNothing);
  });

  testWidgets('every tab survives large text', (tester) async {
    await _pump(tester, _json, textScale: 1.6);
    for (final tab in ['Stats', 'Community', 'Overview']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: tab);
    }
  });
}
