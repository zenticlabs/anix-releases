import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_people_chart.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_rankings_block.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_donut_chart.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_score_bars.dart';
import 'package:flutter/material.dart';

/// How the title does among AniList's users: its places, the scores it got
/// and the lists it is on.
class MediaDetailStats extends StatelessWidget {
  const MediaDetailStats({super.key, required this.media});

  final Media media;

  /// [score100] in the viewer's system, without needless decimals: "9", "4.5".
  static String _scoreText(int score100) {
    final score = ScoreScale.fromHundred(score100);
    return score == score.roundToDouble()
        ? '${score.round()}'
        : score.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final standing = media.standing;
    if (standing.isEmpty) {
      return ErrorEmptyState(
        pose: SuriPose.searchNoResults,
        title: l10n.mediaStatsEmptyTitle,
        message: l10n.mediaStatsEmptyMessage,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        MediaRankingsBlock(standing: standing),
        if (standing.scores.isNotEmpty)
          MediaPeopleChart(
            title: l10n.scoreDistribution,
            labelHeader: l10n.score,
            items: [
              for (final item in standing.scores)
                (label: _scoreText(item.score), count: item.count),
            ],
            nameOf: l10n.mediaScoreName,
            shareOf: l10n.mediaShareOfScores,
            chart: (items, selected, onSelect) => StatsScoreBars(
              items: [
                for (final item in items)
                  (
                    label: item.label,
                    count: item.count,
                    countText: formatStatsShort(l10n, item.count),
                  ),
              ],
              selectedIndex: selected,
              onSelect: onSelect,
            ),
          ),
        if (standing.statuses.isNotEmpty)
          MediaPeopleChart(
            title: l10n.mediaOnLists,
            items: [
              for (final item in standing.statuses)
                (
                  label: statsStatusLabelForApi(l10n, item.status, media.type),
                  count: item.count,
                ),
            ],
            shareOf: l10n.mediaShareOfLists,
            chart: (items, selected, onSelect) => StatsDonutChart(
              items: items,
              colors: [
                for (final item in standing.statuses)
                  AppTheme.listStatusColor(
                    item.status,
                    accent: Theme.of(context).colorScheme.primary,
                  ),
              ],
              selectedIndex: selected,
              onSelect: onSelect,
              minHeight: 0,
              legendFlex: 14,
            ),
          ),
      ],
    );
  }
}
