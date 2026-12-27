import 'package:anix/core/config/app_config.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The app's name over a cover; its X is yellow, like Suri's earring.
class OnboardingWordmark extends StatelessWidget {
  const OnboardingWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    const name = AppConfig.appName;
    return Text.rich(
      TextSpan(
        text: name.substring(0, name.length - 1),
        children: [
          TextSpan(
            text: name.substring(name.length - 1),
            style: const TextStyle(color: AppTheme.brandSun),
          ),
        ],
      ),
      style: TextStyle(
        fontSize: 38,
        height: 1,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.1,
        color: AppTheme.textPrimary,
        shadows: [
          Shadow(
            color: AppTheme.amoledBlack.withValues(alpha: 0.45),
            blurRadius: 10,
            offset: const Offset(0, 1),
          ),
        ],
      ),
    );
  }
}
