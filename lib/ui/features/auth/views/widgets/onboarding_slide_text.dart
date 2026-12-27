import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/balanced_text.dart';
import 'package:anix/ui/features/auth/view_models/onboarding_view_model.dart';
import 'package:flutter/material.dart';

/// The headline and the description of [topic]. The texts of every slide are
/// laid out together, so nothing moves when they change.
class OnboardingSlideText extends StatelessWidget {
  const OnboardingSlideText({super.key, required this.topic});

  final OnboardingTopic topic;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.topCenter,
    children: [
      for (final each in OnboardingTopic.values)
        ExcludeSemantics(
          excluding: each != topic,
          child: AnimatedOpacity(
            opacity: each == topic ? 1 : 0,
            duration: AppMotion.of(context, AppMotion.picture),
            child: _texts(context.l10n, each),
          ),
        ),
    ],
  );

  Widget _texts(AppLocalizations l10n, OnboardingTopic topic) {
    final (title, message) = switch (topic) {
      OnboardingTopic.track => (
        l10n.onboardingTrackTitle,
        l10n.onboardingTrackMessage,
      ),
      OnboardingTopic.newEpisodes => (
        l10n.onboardingEpisodesTitle,
        l10n.onboardingEpisodesMessage,
      ),
      OnboardingTopic.compare => (
        l10n.onboardingCompareTitle,
        l10n.onboardingCompareMessage,
      ),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        BalancedText(
          title,
          maxLines: 4,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 32,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            color: AppTheme.textPrimary,
          ),
        ),
        BalancedText(
          message,
          maxLines: 6,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            height: 1.5,
            letterSpacing: 0,
            fontWeight: FontWeight.w500,
            color: AppTheme.textReading,
          ),
        ),
      ],
    );
  }
}
