import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/auth/view_models/onboarding_view_model.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_avatar.dart';
import 'package:flutter/material.dart';

/// An example of what the app shows about [topic], with a real title: its
/// progress, a new episode or how alike two lists are.
class OnboardingSlideCard extends StatelessWidget {
  const OnboardingSlideCard({
    super.key,
    required this.topic,
    required this.media,
    this.faces = const [],
  });

  final OnboardingTopic topic;
  final Media media;

  /// Pictures of [media]'s characters: the first two stand for the people of
  /// the compare card.
  final List<String> faces;

  /// In English when there is one: nobody signed in yet, so AniList's
  /// `userPreferred` is always romaji here.
  String get _name => media.title.english ?? media.title.userPreferred;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (topic) {
      OnboardingTopic.track => _trackCard(context),
      OnboardingTopic.newEpisodes => _Card(
        leading: const _BellBadge(),
        title: l10n.onboardingDemoEpisodeOut(media.airedEpisodes ?? 12),
        subtitle: _name,
        trailing: Text(
          l10n.timeAgoNow,
          style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
        ),
      ),
      OnboardingTopic.compare => _Card(
        leading: _TwoPeople(faces),
        title: l10n.onboardingDemoPair,
        subtitle: l10n.onboardingDemoInCommon(28),
        trailing: const Text(
          '93%',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            color: AppTheme.textPrimary,
          ),
        ),
      ),
    };
  }

  Widget _trackCard(BuildContext context) {
    final l10n = context.l10n;
    final total = media.totalUnits;
    final progress = total == null ? 42 : (total * 0.4).ceil();
    return _Card(
      leading: MediaCover(
        imageUrl: media.bestCover,
        coverColorHex: media.coverColorHex,
        width: 44,
        height: 60,
        borderRadius: 10,
        hero: false,
      ),
      title: _name,
      subtitle: l10n.listStatusWatching,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Text(
            '$progress / ${total ?? '?'}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
          SizedBox.square(
            dimension: 38,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: total == null ? 0 : progress / total,
                  strokeWidth: 3,
                  strokeCap: StrokeCap.round,
                  backgroundColor: AppTheme.borderSubtle,
                ),
                const Icon(AppIcons.add, size: 20, color: AppTheme.textPrimary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 80),
    padding: const EdgeInsets.fromLTRB(10, 9, 16, 9),
    decoration: BoxDecoration(
      color: AppTheme.surfaceElevated,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.borderSubtle),
    ),
    child: Row(
      spacing: 12,
      children: [
        leading,
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        trailing,
      ],
    ),
  );
}

class _BellBadge extends StatelessWidget {
  const _BellBadge();

  @override
  Widget build(BuildContext context) => Container(
    width: 52,
    height: 52,
    margin: const EdgeInsets.only(left: 4),
    decoration: BoxDecoration(
      color: AppTheme.brandSun,
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Icon(AppIcons.bell, size: 26, color: AppTheme.brandInk),
  );
}

class _TwoPeople extends StatelessWidget {
  const _TwoPeople(this.faces);

  final List<String> faces;

  static const double _step = OnboardingAvatar.size - 12;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4),
    child: SizedBox(
      width: _step + OnboardingAvatar.size,
      height: OnboardingAvatar.size,
      child: Stack(
        children: [
          OnboardingAvatar(imageUrl: faces.firstOrNull),
          Positioned(
            left: _step,
            child: OnboardingAvatar(imageUrl: faces.elementAtOrNull(1)),
          ),
        ],
      ),
    ),
  );
}
