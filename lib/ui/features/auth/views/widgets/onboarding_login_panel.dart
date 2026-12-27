import 'package:anix/core/config/app_config.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/auth/views/widgets/anilist_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The ways into the app at the foot of the onboarding: AniList's sign-in, a
/// new account there, or a look around as a guest.
class OnboardingLoginPanel extends StatelessWidget {
  const OnboardingLoginPanel({super.key, required this.vm});

  final AuthViewModel vm;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vm.error != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.error.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.error.withValues(alpha: 0.4)),
            ),
            child: Text(
              context.l10n.errorText(vm.error!),
              style: TextStyle(color: scheme.error, fontSize: 12.5),
            ),
          ),
          const SizedBox(height: 14),
        ],
        FilledButton(
          onPressed: vm.isLoading
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  vm.launchAniListOAuth();
                },
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            shape: const StadiumBorder(),
            foregroundColor: AppTheme.brandInk,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              if (vm.isLoading)
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
              else
                const AniListMark(color: AppTheme.brandInk),
              Flexible(
                child: Text(
                  l10n.onboardingContinue,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: _QuietButton(
                label: l10n.onboardingCreateAccount,
                onPressed: () =>
                    openExternalLink(context, AppConfig.aniListSignUpUrl),
              ),
            ),
            Flexible(
              child: _QuietButton(
                label: l10n.onboardingJustBrowsing,
                onPressed: vm.isLoading ? null : vm.enterAsGuest,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuietButton extends StatelessWidget {
  const _QuietButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed == null
        ? null
        : () {
            HapticFeedback.selectionClick();
            onPressed!();
          },
    style: TextButton.styleFrom(
      minimumSize: const Size(44, 44),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      foregroundColor: AppTheme.textReading,
    ),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    ),
  );
}
