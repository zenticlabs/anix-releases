import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/cover_hero.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:flutter/material.dart';

/// Cover, title, badges and scores at the top of the detail screen, plus
/// the next-episode countdown when the media is airing.
class MediaDetailHeader extends StatelessWidget {
  const MediaDetailHeader({
    super.key,
    required this.media,
    required this.accent,
    this.coverHeroTag,
  });

  final Media media;
  final Color accent;

  /// The tag of the cover this screen was opened from ([CoverHero.tagFor]).
  final Object? coverHeroTag;

  @override
  Widget build(BuildContext context) {
    final nativeTitle = media.title.nativeTitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.35),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: CoverHero.destination(
                tag: coverHeroTag,
                child: MediaCover(
                  imageUrl: media.bestCover,
                  coverColorHex: media.coverColorHex,
                  width: 112,
                  height: 162,
                  borderRadius: 16,
                  hero: false,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      MediaDetailBadge(
                        label: media.formatLabel(context.l10n),
                        color: accent,
                      ),
                      MediaDetailBadge(
                        label: media.statusLabel(context.l10n),
                        // Green while it airs, as in My List.
                        color: media.isReleasing
                            ? AppTheme.airingGreen
                            : AppTheme.textSecondary,
                      ),
                      if (media.averageScore != null)
                        AppScoreBadge(
                          score100: media.averageScore!.toDouble(),
                          displayText: AppScoreBadge.communityText(
                            media.averageScore!,
                          ),
                          fontSize: 11.5,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    media.title.userPreferred,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      height: 1.18,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (nativeTitle != null &&
                      nativeTitle.toLowerCase() !=
                          media.title.userPreferred.toLowerCase()) ...[
                    const SizedBox(height: 4),
                    Text(
                      nativeTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    [
                      if (media.studios.isNotEmpty) media.studios.first,
                      if (media.season != null && media.seasonYear != null)
                        '${media.season!.label(context.l10n)} ${media.seasonYear}'
                      else if (media.seasonYear != null)
                        '${media.seasonYear}',
                      if (media.totalUnits != null)
                        '${media.totalUnits} ${media.unitLabel(context.l10n)}s',
                    ].join(' • '),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (media.nextAiringEpisode != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withValues(alpha: 0.40)),
            ),
            child: Row(
              children: [
                Icon(AppIcons.clock, size: 18, color: accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.detailNextEpisode(
                      media.nextAiringEpisode!.episode,
                      media.nextAiringEpisode!.countdownLabel(context.l10n),
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
