import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/account_options.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_view.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/edit_entry_sheet.dart';
import 'package:anix/ui/features/profile/view_models/account_options_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_account_options_repository.dart';
import '../helpers/fake_auth.dart';
import '../helpers/fake_media_repository.dart';
import '../helpers/fake_user_repository.dart';
import '../helpers/pump.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'AppRoutes.mediaDetail builds the screen from context and disposes its ViewModel once on pop',
    (tester) async {
      final mediaRepo = RaceFakeMediaRepository();
      final userRepo = RaceFakeUserRepository(mediaRepo);
      final authVm = AuthViewModel(
        authRepository: CountingAuthRepository(
          graphqlService: AniListGraphqlService(),
          storageService: AuthStorageService(),
        ),
        enableDeepLinks: false,
      );
      await authVm.initialize();
      final myListVm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );
      final profileVm = ProfileViewModel(
        userRepository: userRepo,
        authViewModel: authVm,
      );
      addTearDown(myListVm.dispose);
      addTearDown(profileVm.dispose);

      const media = Media(
        id: 50,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Frieren'),
        episodes: 28,
      );

      await tester.pumpWidget(
        withProviders(
          authViewModel: authVm,
          mediaRepository: mediaRepo,
          userRepository: userRepo,
          myListViewModel: myListVm,
          profileViewModel: profileVm,
          child: MaterialApp(
            theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => AppRoutes.mediaDetail(context, media),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(MediaDetailView), findsOneWidget);

      Navigator.of(tester.element(find.byType(MediaDetailView))).pop();
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.byType(MediaDetailView), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'AppRoutes.editEntry loads the profile and account options, then opens '
    'the editor with the categories',
    (tester) async {
      final mediaRepo = RaceFakeMediaRepository();
      final userRepo = RaceFakeUserRepository(mediaRepo);
      final authVm = AuthViewModel(
        authRepository: CountingAuthRepository(
          graphqlService: AniListGraphqlService(),
          storageService: AuthStorageService(),
        ),
        enableDeepLinks: false,
      );
      await authVm.initialize();
      final myListVm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );
      final profileVm = ProfileViewModel(
        userRepository: userRepo,
        authViewModel: authVm,
      );
      final accountVm = AccountOptionsViewModel(
        repository: MemoryAccountOptionsRepository(
          const AccountOptions(
            animeScoring: AdvancedScoring(
              enabled: true,
              categories: ['Story', 'Audio'],
            ),
          ),
        ),
        authViewModel: authVm,
      );
      addTearDown(myListVm.dispose);
      addTearDown(profileVm.dispose);
      addTearDown(accountVm.dispose);

      const media = Media(
        id: 50,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Frieren'),
        episodes: 28,
      );

      await tester.pumpWidget(
        withProviders(
          authViewModel: authVm,
          myListViewModel: myListVm,
          profileViewModel: profileVm,
          accountOptionsViewModel: accountVm,
          child: MaterialApp(
            theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => AppRoutes.editEntry(context, media: media),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );

      expect(profileVm.profile, isNull);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(profileVm.profile, isNotNull);
      expect(find.byType(EditEntrySheet), findsOneWidget);
      expect(find.text('Add to List'), findsOneWidget);
      expect(find.text('SCORE BY CATEGORY'), findsOneWidget);
      expect(find.text('Story'), findsOneWidget);
      expect(find.text('Audio'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
