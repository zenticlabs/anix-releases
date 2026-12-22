import 'package:anix/core/config/app_config.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Login panel at the bottom of the onboarding screen.
class OnboardingLoginPanel extends StatelessWidget {
  const OnboardingLoginPanel({super.key, required this.vm});

  final AuthViewModel vm;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 22, 24, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: AppTheme.surfaceBase,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Wordmark(),
          const SizedBox(height: 10),
          Text(
            context.l10n.onboardingTagline,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: AppTheme.textSecondary,
            ),
          ),
          if (vm.error != null) ...[
            const SizedBox(height: 14),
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
          ],
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: vm.isLoading
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      vm.launchAniListOAuth();
                    },
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: vm.isLoading
                  ? const SizedBox(
                      height: 17,
                      width: 17,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    )
                  : const Icon(AppIcons.login, size: 18),
              label: Text(
                context.l10n.signInWithAniList,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.onboardingNoAccount,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: TextButton(
              onPressed: vm.isLoading
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      vm.enterAsGuest();
                    },
              child: Text(
                context.l10n.onboardingJustBrowsing,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    const name = AppConfig.appName;
    const style = TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.8,
      color: AppTheme.textPrimary,
    );
    // The X of AniX is amber, like Suri's earring.
    final hasX = name.endsWith('X');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text.rich(
          TextSpan(
            style: style,
            children: hasX
                ? [
                    TextSpan(text: name.substring(0, name.length - 1)),
                    const TextSpan(
                      text: 'X',
                      style: TextStyle(color: AppTheme.scoreAmber),
                    ),
                  ]
                : const [TextSpan(text: name)],
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          AppConfig.appSubtitle,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
