import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:anix/ui/features/profile/view_models/user_profile_view_model.dart';
import 'package:anix/ui/features/profile/views/user_profile_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/pump.dart';

class _FailingUserRepository extends FakeUserRepository {
  _FailingUserRepository(super.mediaRepository, this.code);

  final AniListErrorCode code;

  @override
  Future<FullUserProfileData> getFullUserProfile(
    String userName, {
    bool forceRefresh = false,
  }) async => throw AniListException(code, detail: userName);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'UserProfileView opens connections sheet, shared favs and character details',
    (WidgetTester tester) async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final mediaRepo = FakeMediaRepository();
      final userRepo = FakeUserRepository(mediaRepo);
      final myListVm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );
      final profileVm = ProfileViewModel(
        userRepository: userRepo,
        authViewModel: authVm,
      );

      final userProfileVm = UserProfileViewModel(
        username: 'asteristicco',
        userRepository: userRepo,
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );
      addTearDown(userProfileVm.dispose);

      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        withProviders(
          authViewModel: authVm,
          mediaRepository: mediaRepo,
          userRepository: userRepo,
          myListViewModel: myListVm,
          profileViewModel: profileVm,
          child: MaterialApp(
            theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
            home: UserProfileView(
              viewModel: userProfileVm,
              authViewModel: authVm,
              myListViewModel: myListVm,
              profileViewModel: profileVm,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('15 followers'), findsOneWidget);
      expect(find.text('Common'), findsOneWidget);

      await tester.tap(find.text('15 followers'));
      await tester.pumpAndSettle();
      expect(find.text("@asteristicco's connections"), findsOneWidget);
      expect(find.text('Kurisu'), findsOneWidget);

      await tester.tap(find.text('Following (9)'));
      await tester.pumpAndSettle();
      expect(find.text('Mayuri'), findsOneWidget);

      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Rintarou Okabe'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rintarou Okabe'));
      await tester.pumpAndSettle();

      expect(find.text('岡部倫太郎'), findsOneWidget);
      expect(find.text('Favorite in common'), findsOneWidget);
      expect(find.text('Cientista louco Hououin Kyouma.'), findsOneWidget);
    },
  );

  for (final (code, title, pose) in [
    (
      AniListErrorCode.userNotFound,
      'Profile not found',
      SuriPose.searchNoResults,
    ),
    (AniListErrorCode.offline, "Couldn't load the profile", SuriPose.offline),
  ]) {
    testWidgets('a failed profile says why: ${code.name}', (tester) async {
      final authVm = AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      );
      final mediaRepo = FakeMediaRepository();
      final userRepo = _FailingUserRepository(mediaRepo, code);
      final viewModel = UserProfileViewModel(
        username: 'nobody',
        userRepository: userRepo,
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );
      addTearDown(viewModel.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
          home: UserProfileView(
            viewModel: viewModel,
            authViewModel: authVm,
            myListViewModel: MyListViewModel(
              mediaRepository: mediaRepo,
              authViewModel: authVm,
            ),
            profileViewModel: ProfileViewModel(
              userRepository: userRepo,
              authViewModel: authVm,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(title), findsOneWidget);
      expect(
        tester.widget<SuriIllustration>(find.byType(SuriIllustration)).pose,
        pose,
      );
    });
  }
}
