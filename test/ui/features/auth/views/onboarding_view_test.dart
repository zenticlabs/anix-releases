import 'dart:async';

import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/auth/view_models/onboarding_view_model.dart';
import 'package:anix/ui/features/auth/views/onboarding_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('OnboardingView renders AniX 1-tap OAuth and guest button', (
    WidgetTester tester,
  ) async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        home: OnboardingView(
          viewModel: OnboardingViewModel(
            mediaRepository: FakeMediaRepository(),
          ),
          authViewModel: authVm,
        ),
      ),
    );

    expect(find.text('AniX'), findsOneWidget);
    expect(find.text('for AniList'), findsOneWidget);
    expect(find.text('Sign in with AniList'), findsOneWidget);
    expect(find.text('I just want to look around'), findsOneWidget);

    await tester.tap(find.text('I just want to look around'));
    await tester.pumpAndSettle();

    expect(authVm.session.isGuest, isTrue);
    expect(authVm.session.canEnterApp, isTrue);
  });

  testWidgets('shows the linking state while the sign-in runs', (
    WidgetTester tester,
  ) async {
    final repo = _SlowSignInRepository();
    final authVm = AuthViewModel(authRepository: repo, enableDeepLinks: false);
    await authVm.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        home: OnboardingView(
          viewModel: OnboardingViewModel(
            mediaRepository: FakeMediaRepository(),
          ),
          authViewModel: authVm,
        ),
      ),
    );
    expect(find.text('Linking your account'), findsNothing);

    final signIn = authVm.signInWithToken(token: 'token');
    await tester.pump();
    expect(find.text('Linking your account'), findsOneWidget);

    repo.release.complete();
    await signIn;
    await tester.pump();
    expect(find.text('Linking your account'), findsNothing);
  });
}

class _SlowSignInRepository extends FakeAuthRepository {
  final release = Completer<void>();

  @override
  Future<UserProfile> signInWithToken(String token) async {
    await release.future;
    return super.signInWithToken(token);
  }
}
