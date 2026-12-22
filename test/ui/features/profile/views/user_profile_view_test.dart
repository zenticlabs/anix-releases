import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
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
}
