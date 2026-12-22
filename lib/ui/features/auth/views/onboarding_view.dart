import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/auth/view_models/onboarding_view_model.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_hero.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_linking_overlay.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_login_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The first screen: Suri over a wall of trending covers, floating cards that
/// show what the app does, and the sign-in panel at the bottom.
class OnboardingView extends StatelessWidget {
  const OnboardingView({
    super.key,
    required this.viewModel,
    required this.authViewModel,
  });

  /// Owned by `AppRoutes.onboarding`, not disposed here.
  final OnboardingViewModel viewModel;
  final AuthViewModel authViewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([authViewModel, viewModel]),
      builder: (context, _) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: AppTheme.amoledBlack,
            body: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: OnboardingHero(coverUrls: viewModel.coverUrls),
                    ),
                    OnboardingLoginPanel(vm: authViewModel),
                  ],
                ),
                if (authViewModel.isSigningIn)
                  const Positioned.fill(child: OnboardingLinkingOverlay()),
              ],
            ),
          ),
        );
      },
    );
  }
}
