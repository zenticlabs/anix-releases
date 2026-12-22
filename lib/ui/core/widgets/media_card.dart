import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/cover_foot.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// A cover with its title below and one fact on its foot: [fact], else the
/// community score out of 10 beside a star. [listLabel] (the viewer's list
/// status) closes the line under the title, in the accent color.
class MediaPosterCard extends StatelessWidget {
  const MediaPosterCard({
    super.key,
    required this.media,
    required this.onTap,
    this.fact,
    this.subtitle,
    this.listLabel,
    this.onLongPress,
    this.width = 132,
  });

  static const double _radius = 14;

  final Media media;
  final VoidCallback onTap;
  final String? fact;
  final String? subtitle;
  final String? listLabel;
  final VoidCallback? onLongPress;
  final double width;

  @override
  Widget build(BuildContext context) {
    final score = media.averageScore;
    final Widget? shown = fact != null
        ? Text(fact!, style: CoverFoot.textStyle)
        : score == null
        ? null
        : _StarScore(score);
    final subtitle = this.subtitle;
    final listLabel = this.listLabel;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 0.70,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MediaCover(
                    imageUrl: media.bestCover,
                    coverColorHex: media.coverColorHex,
                  ),
                  if (shown != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: CoverFoot(radius: _radius, child: shown),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 7),
            Text(
              media.title.userPreferred,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                height: 1.2,
                color: AppTheme.textPrimary,
              ),
            ),
            if (subtitle != null || listLabel != null) ...[
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  children: [
                    if (subtitle != null) TextSpan(text: subtitle),
                    if (subtitle != null && listLabel != null)
                      const TextSpan(text: ' • '),
                    if (listLabel != null)
                      TextSpan(
                        text: listLabel,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// AniList's 0–100 score as "★ 8.4".
class _StarScore extends StatelessWidget {
  const _StarScore(this.score100);

  final int score100;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(AppIcons.star, size: 12, color: AppTheme.scoreAmber),
      const SizedBox(width: 3),
      Text(
        AppScoreBadge.communityText(score100),
        style: CoverFoot.textStyle.copyWith(fontWeight: FontWeight.w700),
      ),
    ],
  );
}
