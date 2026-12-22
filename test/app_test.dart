import 'dart:async';

import 'package:anix/app.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/auth/views/appearance_setup_view.dart';
import 'package:anix/ui/features/home/views/main_shell_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_auth.dart';
import 'helpers/fake_media_repository.dart';
import 'helpers/fake_notification_repository.dart';
import 'helpers/fake_user_repository.dart';
import 'helpers/pump.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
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
      expect(find.text('Minha Lista'), findsOneWidget);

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

  testWidgets(
    'AniXApp shows AppearanceSetupView on launch when forceAppearanceSetupOnLaunch is true and transitions to MainShellView on Continuar',
    (tester) async {
      usePortugueseLocale(tester);
      SharedPreferences.setMockInitialValues({
        'anilist_username': 'animefan',
        'anilist_user_id': 8106793,
        'anix_appearance_setup_completed': true,
      });
      final graphql = AniListGraphqlService();
      addTearDown(graphql.close);

      final authRepo = AuthRepository(
        graphqlService: graphql,
        storageService: AuthStorageService(
          secureStorage: MemorySecureStorage('fake_token'),
        ),
      );
      final mediaRepo = StaticListMediaRepository(graphql);
      final userRepo = StubProfileUserRepository(graphql, mediaRepo);

      await tester.pumpWidget(
        AniXApp(
          authRepositoryOverride: authRepo,
          mediaRepositoryOverride: mediaRepo,
          userRepositoryOverride: userRepo,
          notificationRepositoryOverride: FakeNotificationRepository(unread: 0),
          forceAppearanceSetupOnLaunch: true,
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppearanceSetupView), findsOneWidget);
      expect(find.byType(MainShellView), findsNothing);

      await tester.tap(find.text('Vermelho'));
      await tester.pump();
      await tester.scrollUntilVisible(
        find.text('Rank'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.tap(find.text('Rank'));
      await tester.pump();
      await tester.tap(find.text('Continuar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.byType(AppearanceSetupView), findsNothing);
      expect(find.byType(MainShellView), findsOneWidget);
      expect(ScoreStyleController.current, AppScoreStyle.rank);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'AniXApp shows AppearanceSetupView only on first login when forceAppearanceSetupOnLaunch is false',
    (tester) async {
      usePortugueseLocale(tester);
      SharedPreferences.setMockInitialValues({
        'anilist_username': 'animefan',
        'anilist_user_id': 8106793,
        'anix_appearance_setup_completed': false,
      });
      final graphql = AniListGraphqlService();
      addTearDown(graphql.close);

      final authRepo = AuthRepository(
        graphqlService: graphql,
        storageService: AuthStorageService(
          secureStorage: MemorySecureStorage('fake_token'),
        ),
      );
      final mediaRepo = StaticListMediaRepository(graphql);
      final userRepo = StubProfileUserRepository(graphql, mediaRepo);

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
      await tester.pumpAndSettle();

      expect(find.byType(AppearanceSetupView), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byType(MainShellView), findsOneWidget);

      // Next session skips AppearanceSetupView because completion was persisted.
      final nextVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      addTearDown(nextVm.dispose);
      await nextVm.initialize();
      expect(nextVm.session.hasCompletedAppearanceSetup, isTrue);
      expect(nextVm.shouldShowAppearanceSetup, isFalse);
    },
  );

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

    final bar = find.byType(NavigationBar);
    int tab() => tester.widget<NavigationBar>(bar).selectedIndex;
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
      await tester.tap(
        find
            .descendant(of: bar, matching: find.byType(NavigationDestination))
            .at(index),
      );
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
