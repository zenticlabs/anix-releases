import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:flutter/material.dart';

class ProfileMilestonesSummaryRow extends StatelessWidget {
  const ProfileMilestonesSummaryRow({
    super.key,
    required this.animeStats,
    required this.mangaStats,
  });

  final MediaStatsSummary animeStats;
  final MediaStatsSummary mangaStats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final hasAnime = animeStats.count > 0;
    final hasManga = mangaStats.count > 0;

    if (!hasAnime && !hasManga) {
      return Text(
        l10n.noStatsYet,
        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
      );
    }

    // Anime and manga side by side in one block.
    final blocks = <Widget>[
      if (hasAnime)
        _SummaryMediumBlock(
          title: l10n.anime,
          accent: scheme.primary,
          value: animeStats.daysWatched.toStringAsFixed(1),
          valueLabel: l10n.daysWithEpisodes(
            formatStatsInt(l10n, animeStats.episodesWatched),
          ),
          count: animeStats.count,
          meanScore: animeStats.meanScore,
        ),
      if (hasManga)
        _SummaryMediumBlock(
          title: l10n.manga,
          accent: AppTheme.scoreAmber,
          value: formatStatsInt(l10n, mangaStats.chaptersRead),
          valueLabel: mangaStats.volumesRead > 0
              ? l10n.chaptersWithVolumes(
                  formatStatsInt(l10n, mangaStats.volumesRead),
                )
              : l10n.chaptersUnit(mangaStats.chaptersRead),
          count: mangaStats.count,
          meanScore: mangaStats.meanScore,
        ),
    ];

    return SolidBlock(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < blocks.length; i++) ...[
            if (i > 0) const SizedBox(width: 18),
            Expanded(child: blocks[i]),
          ],
        ],
      ),
    );
  }
}

class _SummaryMediumBlock extends StatelessWidget {
  const _SummaryMediumBlock({
    required this.title,
    required this.accent,
    required this.value,
    required this.valueLabel,
    required this.count,
    required this.meanScore,
  });

  final String title;
  final Color accent;
  final String value;
  final String valueLabel;
  final int count;
  final double meanScore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: accent,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            height: 1.15,
            color: AppTheme.textPrimary,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
        Text(
          valueLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTheme.textSecondary,
            ),
            children: [
              TextSpan(
                text: formatStatsInt(l10n, count),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextSpan(text: ' ${l10n.titlesUnit(count)} · '),
              TextSpan(
                text: meanScore > 0 ? ScoreScale.text(meanScore) : '—',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: meanScore > 0
                      ? AppScoreBadge.semanticColor(meanScore)
                      : AppTheme.textPrimary,
                ),
              ),
              TextSpan(text: ' ${l10n.meanScoreLower}'),
            ],
          ),
        ),
      ],
    );
  }
}
