import 'dart:async';

import 'package:anix/app.dart';
import 'package:anix/core/config/app_config.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/home/views/main_shell_view.dart';
import 'package:anix/ui/features/home/views/widgets/main_nav_bar.dart';
import 'package:anix/ui/features/my_list/views/my_list_view.dart';
import 'package:anix/ui/features/news/views/news_view.dart';
import 'package:anix/ui/features/welcome/views/widgets/welcome_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_auth.dart';
import 'helpers/fake_media_repository.dart';
import 'helpers/fake_notification_repository.dart';
import 'helpers/fake_user_repository.dart';
import 'helpers/nav_bar.dart';
import 'helpers/pump.dart';
import 'helpers/sample_entries.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({'anix_seen_news': AppConfig.news});
  });

  tearDown(() {
    ScoreStyleController.set(AppScoreStyle.minimal);
  });

  testWidgets(
    'AniXApp initializes without LateInitializationError and pops pushed routes on auth change',
    (tester) async {
      usePortugueseLocale(tester);
      final mediaRepo = RaceFakeMediaRepository();
      final userRepo = RaceFakeUserRepository(mediaRepo);
      final graphql = AniListGraphqlService();
      final authRepo = CountingAuthRepository(
        graphqlService: graphql,
        storageService: AuthStorageService(),
      );

      await tester.pumpWidget(
        AniXApp(
          authRepositoryOverride: authRepo,
          mediaRepositoryOverride: mediaRepo,
          userRepositoryOverride: userRepo,
          notificationRepositoryOverride: FakeNotificationRepository(unread: 0),
          forceAppearanceSetupOnLaunch: false,
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(find.byType(MyListView), findsOneWidget);

      // Push a route onto the root Navigator and verify popping it cleanly.
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (ctx) => Scaffold(
              body: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Pushed Detail'),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Pushed Detail'), findsOneWidget);

      await tester.tap(find.text('Pushed Detail'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Pushed Detail'), findsNothing);
      expect(tester.takeException(), isNull);
      graphql.close();
    },
  );

  testWidgets('the first time of an account opens with a card over its list, '
      'and only then', (tester) async {
    usePortugueseLocale(tester);
    SharedPreferences.setMockInitialValues({
      'anilist_username': 'animefan',
      'anilist_user_id': 8106793,
    });
    final graphql = AniListGraphqlService();
    addTearDown(graphql.close);
    final authRepo = AuthRepository(
      graphqlService: graphql,
      storageService: AuthStorageService(
        secureStorage: MemorySecureStorage('fake_token'),
      ),
    );
    final mediaRepo = StaticListMediaRepository(graphql, [sampleEntry(id: 1)]);
    await tester.pumpWidget(
      AniXApp(
        authRepositoryOverride: authRepo,
        mediaRepositoryOverride: mediaRepo,
        userRepositoryOverride: StubProfileUserRepository(graphql, mediaRepo),
        notificationRepositoryOverride: FakeNotificationRepository(unread: 0),
        forceAppearanceSetupOnLaunch: false,
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(MainShellView), findsOneWidget);
    expect(find.byType(WelcomeCard), findsOneWidget);
    expect(find.text('Oi, animefan!'), findsOneWidget);

    await tester.tap(find.text('Pular'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(WelcomeCard), findsNothing);
    expect(find.byType(MainShellView), findsOneWidget);
    expect(tester.takeException(), isNull);

    final nextVm = AuthViewModel(
      authRepository: authRepo,
      enableDeepLinks: false,
    );
    addTearDown(nextVm.dispose);
    await nextVm.initialize();
    expect(nextVm.shouldShowAppearanceSetup, isFalse);
  });

  testWidgets('who updates is told the news over the app, and only once', (
    tester,
  ) async {
    usePortugueseLocale(tester);
    SharedPreferences.setMockInitialValues({
      'anilist_username': 'animefan',
      'anilist_user_id': 8106793,
      'anix_appearance_setup_completed': true,
    });
    final graphql = AniListGraphqlService();
    addTearDown(graphql.close);
    final mediaRepo = StaticListMediaRepository(graphql, [sampleEntry(id: 1)]);
    Future<void> open() async {
      await tester.pumpWidget(
        AniXApp(
          key: UniqueKey(),
          authRepositoryOverride: AuthRepository(
            graphqlService: graphql,
            storageService: AuthStorageService(
              secureStorage: MemorySecureStorage('fake_token'),
            ),
          ),
          mediaRepositoryOverride: mediaRepo,
          userRepositoryOverride: StubProfileUserRepository(graphql, mediaRepo),
          notificationRepositoryOverride: FakeNotificationRepository(unread: 0),
          forceAppearanceSetupOnLaunch: false,
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await open();
    expect(find.byType(NewsView), findsOneWidget);
    await tester.tap(find.text('Começar'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(NewsView), findsNothing);
    expect(find.byType(MainShellView), findsOneWidget);

    await open();
    expect(find.byType(NewsView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('out of sight, it gives the memory of pictures back', (
    tester,
  ) async {
    final mediaRepo = RaceFakeMediaRepository();
    await tester.pumpWidget(
      AniXApp(
        authRepositoryOverride: CountingAuthRepository(
          graphqlService: AniListGraphqlService(),
          storageService: AuthStorageService(),
        ),
        mediaRepositoryOverride: mediaRepo,
        userRepositoryOverride: RaceFakeUserRepository(mediaRepo),
        notificationRepositoryOverride: FakeNotificationRepository(unread: 0),
        forceAppearanceSetupOnLaunch: false,
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final cache = PaintingBinding.instance.imageCache;
    final picture = await tester.runAsync(() => createTestImage(width: 8));
    cache.putIfAbsent(
      'picture',
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: picture!)),
      ),
    );
    expect(cache.currentSize, greaterThan(0));

    void go(AppLifecycleState state) =>
        tester.binding.handleAppLifecycleStateChanged(state);
    addTearDown(() => go(AppLifecycleState.resumed));
    go(AppLifecycleState.inactive);
    expect(cache.currentSize, greaterThan(0), reason: 'only behind a sheet');
    go(AppLifecycleState.hidden);
    await tester.pump();
    go(AppLifecycleState.paused);
    expect(cache.currentSize, 0);
    expect(tester.binding.hasScheduledFrame, isTrue);
  });

  testWidgets('back goes to the first tab before leaving the app', (
    tester,
  ) async {
    usePortugueseLocale(tester);
    final mediaRepo = RaceFakeMediaRepository();
    final graphql = AniListGraphqlService();
    addTearDown(graphql.close);
    await tester.pumpWidget(
      AniXApp(
        authRepositoryOverride: CountingAuthRepository(
          graphqlService: graphql,
          storageService: AuthStorageService(),
        ),
        mediaRepositoryOverride: mediaRepo,
        userRepositoryOverride: RaceFakeUserRepository(mediaRepo),
        notificationRepositoryOverride: FakeNotificationRepository(unread: 0),
        forceAppearanceSetupOnLaunch: false,
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    int tab() => tester.widget<MainNavBar>(find.byType(MainNavBar)).index;
    PopScope<Object?> scope() => tester.widget<PopScope<Object?>>(
      find
          .descendant(
            of: find.byType(MainShellView),
            matching: find.byWidgetPredicate((w) => w is PopScope),
          )
          .first,
    );
    expect(tab(), 0);
    expect(scope().canPop, isTrue);

    for (final index in [1, 2, 3]) {
      await tester.tap(navTab(index));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tab(), index);
      expect(scope().canPop, isFalse);
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tab(), 0);
    }
    expect(tester.takeException(), isNull);
  });
}
