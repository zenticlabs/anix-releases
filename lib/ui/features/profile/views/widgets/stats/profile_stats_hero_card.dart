import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:flutter/material.dart';

/// The totals at the top of the Stats tab.
class ProfileStatsHeroCard extends StatelessWidget {
  const ProfileStatsHeroCard({
    super.key,
    required this.stats,
    required this.mediaType,
  });

  final MediaStatsSummary stats;
  final MediaType mediaType;

  @override
  Widget build(BuildContext context) {
    final isAnime = mediaType == MediaType.anime;
    final hours = (stats.minutesWatched / 60).round();
    final avgPerTitle = stats.count > 0
        ? (isAnime
              ? (stats.episodesWatched / stats.count)
              : (stats.chaptersRead / stats.count))
        : 0.0;

    return SolidBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAnime
                          ? context.l10n.daysWatched(
                              stats.daysWatched.toStringAsFixed(1),
                            )
                          : context.l10n.chaptersRead(
                              formatStatsInt(context.l10n, stats.chaptersRead),
                            ),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textPrimary,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAnime
                          ? context.l10n.hoursAndEpisodes(
                              formatStatsInt(context.l10n, hours),
                              formatStatsInt(
                                context.l10n,
                                stats.episodesWatched,
                              ),
                            )
                          : context.l10n.volumesCompleted(
                              formatStatsInt(context.l10n, stats.volumesRead),
                            ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(
            height: 1,
            thickness: 1,
            color: AppTheme.borderSubtle.withValues(alpha: 0.75),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _HeroMetric(
                  label: isAnime ? context.l10n.anime : context.l10n.manga,
                  value: formatStatsInt(context.l10n, stats.count),
                ),
              ),
              Expanded(
                child: _HeroMetric(
                  label: context.l10n.meanScore,
                  value: stats.meanScore > 0
                      ? ScoreScale.text(stats.meanScore)
                      : '—',
                  valueColor: stats.meanScore > 0
                      ? AppScoreBadge.semanticColor(stats.meanScore)
                      : null,
                ),
              ),
              Expanded(
                child: _HeroMetric(
                  label: isAnime
                      ? context.l10n.meanPerAnime
                      : context.l10n.meanPerManga,
                  value: avgPerTitle > 0
                      ? isAnime
                            ? context.l10n.episodesShortValue(
                                avgPerTitle.toStringAsFixed(0),
                              )
                            : context.l10n.chaptersShortValue(
                                avgPerTitle.toStringAsFixed(0),
                              )
                      : '—',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: valueColor ?? AppTheme.textPrimary,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
      ],
    );
  }
}
