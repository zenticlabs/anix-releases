import 'package:anix/core/config/app_language.dart';
import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/views/appearance_settings_view.dart';
import 'package:anix/ui/features/profile/views/settings_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/pump.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    ScoreStyleController.set(AppScoreStyle.minimal);
  });

  testWidgets(
    'SettingsView navigates to Aparência and switches list and score styles',
    (WidgetTester tester) async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');
      final listVm = MyListViewModel(
        mediaRepository: FakeMediaRepository(),
        authViewModel: authVm,
      );
      addTearDown(listVm.dispose);

      await tester.pumpWidget(
        withProviders(
          authViewModel: authVm,
          myListViewModel: listVm,
          child: MaterialApp(
            theme: AppTheme.dark,
            home: SettingsView(authViewModel: authVm),
          ),
        ),
      );

      expect(find.text('Conectado ao AniList'), findsNothing);
      expect(find.text('ON THIS DEVICE'), findsOneWidget);
      expect(find.text('ABOUT'), findsOneWidget);

      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();

      expect(find.text('PRÉ-VISUALIZAÇÃO'), findsNothing);
      expect(find.text('SCORE STYLE'), findsOneWidget);

      await tester.ensureVisible(find.text('Compact').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Compact').last);
      await tester.pumpAndSettle();
      expect(listVm.viewMode, ListViewMode.compact);

      await tester.ensureVisible(find.text('Rank'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rank'));
      await tester.pumpAndSettle();
      expect(authVm.session.scoreStyle, AppScoreStyle.rank);
    },
  );

  testWidgets(
    'SettingsView shows Importar do MyAnimeList when authenticated and hides for guests',
    (tester) async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      var opened = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: SettingsView(
            authViewModel: authVm,
            onOpenMalImport: () => opened = true,
          ),
        ),
      );

      expect(find.text('DATA'), findsOneWidget);
      expect(find.text('Import from MyAnimeList'), findsOneWidget);
      await tester.tap(find.text('Import from MyAnimeList'));
      await tester.pumpAndSettle();
      expect(opened, isTrue);

      await authVm.enterAsGuest();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: SettingsView(authViewModel: authVm, onOpenMalImport: () {}),
        ),
      );
      expect(find.text('DATA'), findsNothing);
      expect(find.text('Import from MyAnimeList'), findsNothing);
      expect(find.text('Help and suggestions'), findsNothing);

      // Guests read AniX's forum too, when the build has it.
      var asked = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: SettingsView(
            authViewModel: authVm,
            onOpenAniXForum: () => asked = true,
          ),
        ),
      );
      await tester.tap(find.text('Help and suggestions'));
      expect(asked, isTrue);
    },
  );

  testWidgets(
    'AppearanceSettingsView omits live preview/classic/filete/descriptions and persists AppScoreStyle by name at 1.6x TextScaler',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final graphql = AniListGraphqlService();
      addTearDown(graphql.close);

      final authRepo = AuthRepository(
        graphqlService: graphql,
        storageService: AuthStorageService(
          secureStorage: MemorySecureStorage(),
        ),
      );
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      addTearDown(authVm.dispose);
      await authVm.initialize();

      final listVm = MyListViewModel(
        mediaRepository: FakeMediaRepository(),
        authViewModel: authVm,
      );
      addTearDown(listVm.dispose);

      expect(authVm.session.scoreStyle, AppScoreStyle.minimal);
      expect(ScoreStyleController.notifier.value, AppScoreStyle.minimal);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
          child: MaterialApp(
            theme: AppTheme.dark,
            home: AppearanceSettingsView(
              authViewModel: authVm,
              myListViewModel: listVm,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('PRÉ-VISUALIZAÇÃO'), findsNothing);
      expect(find.text('Toque para interagir'), findsNothing);
      expect(find.text('Clássico'), findsNothing);
      expect(find.text('Filete'), findsNothing);
      expect(find.textContaining('Sem caixa nem barra'), findsNothing);
      expect(find.textContaining('Pílula escura com estrela'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Compact').first,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.tap(find.text('Compact').first);
      await tester.pump();

      expect(authVm.session.scoreStyle, AppScoreStyle.compact);
      expect(ScoreStyleController.notifier.value, AppScoreStyle.compact);

      await tester.scrollUntilVisible(
        find.text('Rank'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.tap(find.text('Rank'));
      await tester.pump();

      expect(authVm.session.scoreStyle, AppScoreStyle.rank);
      expect(ScoreStyleController.notifier.value, AppScoreStyle.rank);

      expect(authVm.session.navStyle, AppNavStyle.floating);
      await tester.scrollUntilVisible(
        find.text('Fixed'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.tap(find.text('Fixed'));
      await tester.pump();
      expect(authVm.session.navStyle, AppNavStyle.fixed);
      expect(tester.takeException(), isNull);

      // Reload into a fresh AuthViewModel to verify name-based persistence.
      final reloadedVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      addTearDown(reloadedVm.dispose);
      await reloadedVm.initialize();
      expect(reloadedVm.session.scoreStyle, AppScoreStyle.rank);
      expect(reloadedVm.session.navStyle, AppNavStyle.fixed);
      expect(ScoreStyleController.notifier.value, AppScoreStyle.rank);
    },
  );

  testWidgets('Language picks the app language from a sheet', (
    WidgetTester tester,
  ) async {
    final authRepo = FakeAuthRepository();
    final authVm = AuthViewModel(
      authRepository: authRepo,
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');

    await tester.pumpWidget(
      withProviders(
        authViewModel: authVm,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: SettingsView(authViewModel: authVm),
        ),
      ),
    );

    expect(find.text('App language'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);

    await tester.tap(find.text('App language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();

    expect(authVm.session.language, AppLanguage.spanish);
    expect(authRepo.language, AppLanguage.spanish);
    expect(find.text('Español'), findsOneWidget); // the tile's subtitle
  });
}

final AppLocalizations enL10n = lookupAppLocalizations(const Locale('en'));
