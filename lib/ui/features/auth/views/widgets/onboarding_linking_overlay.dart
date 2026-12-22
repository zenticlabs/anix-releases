import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';

/// Covers the onboarding screen while the AniList redirect is turned into a
/// session, so the user sees the app working after coming back from the
/// browser.
class OnboardingLinkingOverlay extends StatelessWidget {
  const OnboardingLinkingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppTheme.amoledBlack.withValues(alpha: 0.94),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SuriIllustration(
                  pose: SuriPose.linkingAccount,
                  size: 168,
                ),
                const SizedBox(height: 16),
                Text(
                  context.l10n.signingInTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.signingInMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                const SizedBox(
                  width: 160,
                  child: ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(4)),
                    child: LinearProgressIndicator(minHeight: 5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
