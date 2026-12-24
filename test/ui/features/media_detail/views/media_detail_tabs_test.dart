import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_view.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_character_cell.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_header.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_tab_page.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_staff_card.dart';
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
      for (var i = 0; i < 12; i++)
        {
          'role': i < 4 ? 'MAIN' : 'SUPPORTING',
          'node': {
            'id': i,
            'name': {'full': 'Character $i'},
          },
          'voiceActors': [
            {
              'id': 100 + i,
              'name': {'full': 'Seiyuu $i'},
              'languageV2': 'Japanese',
            },
            {
              'id': 200 + i,
              'name': {'full': 'Actor $i'},
              'languageV2': 'English',
            },
          ],
        },
    ],
  },
  'staff': {
    'edges': [
      for (var i = 0; i < 3; i++)
        {
          'role': 'Director of a department with a long name',
          'node': {
            'id': i,
            'name': {'full': 'Person $i'},
          },
        },
    ],
  },
};

class _DetailsRepository extends RaceFakeMediaRepository {
  _DetailsRepository(this.json);
  final Map<String, dynamic> json;
  static int asked = 0;

  @override
  Future<Media> getMediaDetails(
    int mediaId, {
    bool forceRefresh = false,
  }) async {
    asked++;
    return Media.fromJson(json);
  }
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
  await tester.scrollUntilVisible(find.text(text), 120, scrollable: _tabList);
  await tester.pumpAndSettle();
}

/// The list of the tab in sight.
final Finder _tabList = find
    .descendant(
      of: find.byType(MediaDetailTabPage),
      matching: find.byType(Scrollable),
    )
    .first;

Future<void> _toEnd(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.fling(find.byType(TabBarView), const Offset(0, -500), 3000);
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows two rows of tags, all in a sheet, spoilers when asked', (
    tester,
  ) async {
    await _pump(tester, _json);
    await _show(tester, 'Genres and tags');
    expect(find.text('Fantasy'), findsOneWidget);
    expect(find.textContaining('Tag 0'), findsOneWidget);
    expect(find.textContaining('Tag 7'), findsNothing);
    final tops = {
      for (final pill in find.textContaining(RegExp('Tag |Fantasy')).evaluate())
        tester.getRect(find.byWidget(pill.widget)).top,
    };
    expect(tops, hasLength(2));

    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tag 7'), findsOneWidget);
    expect(find.textContaining('Twist'), findsNothing);

    await tester.tap(find.text('Show 1 spoiler'));
    await tester.pumpAndSettle();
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

  testWidgets('Cast splits the characters, the language is in their list', (
    tester,
  ) async {
    await _pump(tester, _json, height: 2400);
    await tester.tap(find.text('Cast'));
    await tester.pumpAndSettle();
    // Four main ones, two rows of the others.
    expect(find.byType(MediaCharacterCell), findsNWidgets(10));
    expect(find.byType(MediaStaffCard), findsNWidgets(3));
    expect(
      tester.getRect(find.text('Character 4')).top,
      greaterThan(tester.getRect(find.text('Supporting')).bottom),
    );
    expect(find.text('Seiyuu 0'), findsOneWidget);

    expect(find.text('Japanese'), findsNothing);
    expect(find.bySemanticsLabel('See all: Characters'), findsOneWidget);
  });

  testWidgets('a swipe changes the tab, and its pill', (tester) async {
    await _pump(tester, _json);
    await tester.fling(find.byType(TabBarView), const Offset(-300, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.text('Character 0'), findsOneWidget);
    expect(find.text('Synopsis'), findsNothing);
    final cast = tester.widget<PillTab>(find.widgetWithText(PillTab, 'Cast'));
    expect(cast.active, isTrue);
  });

  testWidgets('the name takes the bar once the header is gone', (tester) async {
    await _pump(tester, _json, height: 480);
    expect(find.text('Frieren'), findsOneWidget);
    await tester.fling(find.byType(TabBarView), const Offset(0, -400), 3000);
    await tester.pumpAndSettle();
    expect(find.text('Frieren').hitTestable(), findsOneWidget);
    expect(
      tester.getRect(find.text('Frieren').hitTestable()).bottom,
      lessThan(kToolbarHeight),
    );
  });

  testWidgets('the banner goes up slower than the cover', (tester) async {
    await _pump(tester, _json, height: 600);
    // The banner comes first, then the cover over its foot.
    final pictures = find.descendant(
      of: find.byType(MediaDetailHeader),
      matching: find.byType(MediaCover),
    );
    final banner = tester.getRect(pictures.at(0)).top;
    final cover = tester.getRect(pictures.at(1)).top;
    await tester.drag(find.byType(TabBarView), const Offset(0, -100));
    await tester.pump();
    final coverMoved = cover - tester.getRect(pictures.at(1)).top;
    expect(coverMoved, greaterThan(50));
    expect(
      banner - tester.getRect(pictures.at(0)).top,
      moreOrLessEquals(coverMoved / 2),
    );
  });

  testWidgets('pulling down asks for the details again', (tester) async {
    await _pump(tester, _json);
    final before = _DetailsRepository.asked;
    await tester.fling(find.byType(TabBarView), const Offset(0, 400), 1200);
    await tester.pumpAndSettle();
    expect(_DetailsRepository.asked, before + 1);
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
    await _toEnd(tester);
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    final tabs = tester.getRect(find.text('Stats'));
    final ranking = tester.getRect(find.text('Ranking'));
    expect(ranking.top, greaterThan(tabs.bottom));
    expect(ranking.top - tabs.bottom, lessThan(60));

    // One with little to show leaves the bar where it was.
    await tester.tap(find.text('Social'));
    await tester.pumpAndSettle();
    expect(find.text('No reviews yet'), findsOneWidget);
    expect(tester.getRect(find.text('Stats')).top, tabs.top);
  });

  testWidgets('says when there are no stats nor reviews', (tester) async {
    await _pump(tester, {
      'id': 50,
      'title': {'userPreferred': 'Frieren'},
    });
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('No stats yet'), findsOneWidget);
    await tester.tap(find.text('Social'));
    await tester.pumpAndSettle();
    expect(find.text('No reviews yet'), findsOneWidget);
  });

  testWidgets('asks for discussions once Social opens', (tester) async {
    final forum = FakeForumRepository();
    await _pump(tester, _json, forum: forum, textScale: 1.6);
    expect(forum.asked, isEmpty);
    for (final tab in ['Social', 'Stats', 'Social']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
    }
    expect(forum.asked, hasLength(1));
    expect(find.text('Discussions'), findsOneWidget);
    expect(find.text('Thread 1'), findsOneWidget);
    expect(find.bySemanticsLabel('See all: Discussions'), findsOneWidget);
    expect(find.text('No reviews yet'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every tab survives large text', (tester) async {
    await _pump(tester, _json, textScale: 1.6);
    for (final tab in ['Cast', 'Stats', 'Social', 'Overview']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      await _toEnd(tester);
      expect(tester.takeException(), isNull, reason: tab);
    }
  });
}
