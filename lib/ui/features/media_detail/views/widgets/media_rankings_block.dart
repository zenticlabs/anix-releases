import 'package:anix/domain/models/media_standing.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_controls.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_table.dart';
import 'package:flutter/material.dart';

/// The title's best places by score and by popularity, and how many people
/// favourited it; "See all" lists its places in every period.
class MediaRankingsBlock extends StatefulWidget {
  const MediaRankingsBlock({super.key, required this.standing});

  final MediaStanding standing;

  @override
  State<MediaRankingsBlock> createState() => _MediaRankingsBlockState();
}

class _MediaRankingsBlockState extends State<MediaRankingsBlock> {
  bool _expanded = false;

  static String _periodLabel(AppLocalizations l10n, RankingPeriod period) =>
      switch (period) {
        (season: _, year: null) => l10n.mediaRankingAllTime,
        (season: null, :final year) => '$year',
        (:final season?, :final year) => '${season.label(l10n)} $year',
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final standing = widget.standing;
    final periods = {for (final r in standing.rankings) r.period};
    final expandable = periods.length > 1;

    Widget place(String label, MediaRanking ranking) => _Fact(
      value: '#${ranking.rank}',
      label: label,
      note: _periodLabel(l10n, ranking.period),
    );

    StatsTableCell cell(RankingPeriod period, {required bool byScore}) {
      final rank = standing.rankings
          .where((r) => r.period == period && r.byScore == byScore)
          .firstOrNull
          ?.rank;
      return (
        text: rank == null ? '–' : '#$rank',
        color: rank == null ? AppTheme.textMuted : AppTheme.textPrimary,
        bold: rank != null,
      );
    }

    final facts = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        if (standing.best(byScore: true) case final best?)
          Expanded(child: place(l10n.mediaHighestRated, best)),
        if (standing.best(byScore: false) case final best?)
          Expanded(child: place(l10n.mediaMostPopular, best))
        else
          Expanded(
            child: _Fact(
              value: formatStatsShort(l10n, standing.popularity),
              label: l10n.mediaOnLists,
            ),
          ),
        Expanded(
          child: _Fact(
            value: formatStatsShort(l10n, standing.favourites),
            label: l10n.favorites,
          ),
        ),
      ],
    );
    if (periods.isEmpty) return SolidBlock(child: facts);

    return SolidBlock(
      header: StatsBlockHeader(
        title: l10n.mediaRankings,
        expanded: _expanded,
        onToggle: expandable
            ? () => setState(() => _expanded = !_expanded)
            : null,
      ),
      padding: StatsBlockHeader.blockPadding(expandable: expandable),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          facts,
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: expandable && _expanded
                ? StatsTable(
                    labelHeader: l10n.mediaRankingPeriod,
                    headers: [l10n.mediaHighestRated, l10n.mediaMostPopular],
                    rows: [
                      for (final period in periods)
                        (
                          label: _periodLabel(l10n, period),
                          dot: null,
                          selected: false,
                          cells: [
                            cell(period, byScore: true),
                            cell(period, byScore: false),
                          ],
                        ),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.value, required this.label, this.note});

  final String value;
  final String label;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          if (note case final note?)
            Text(
              note,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
            ),
        ],
      ),
    );
  }
}
