import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/profile_stats_analytics.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/chart_readout.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_controls.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Histogram of the scores given (10 to 1). The selected one, at first the
/// most common, is read below with its split by list status; "See all" shows
/// that split for every score.
class ProfileScoreDistributionCard extends StatefulWidget {
  const ProfileScoreDistributionCard({
    super.key,
    required this.scores,
    this.entries = const [],
    this.scoreFormat = 'POINT_10_DECIMAL',
    this.mediaType = MediaType.anime,
  });

  final List<ScoreStat> scores;
  final List<MediaListEntry> entries;
  final String scoreFormat;
  final MediaType mediaType;

  @override
  State<ProfileScoreDistributionCard> createState() =>
      _ProfileScoreDistributionCardState();
}

class _ProfileScoreDistributionCardState
    extends State<ProfileScoreDistributionCard> {
  /// The tapped score; until then, the most common one.
  int? _selectedBucket;
  bool _expanded = false;
  late List<ScoreBucketBreakdown> _buckets;

  static const List<MediaListStatus> _statusOrder = [
    MediaListStatus.completed,
    MediaListStatus.current,
    MediaListStatus.repeating,
    MediaListStatus.paused,
    MediaListStatus.dropped,
    MediaListStatus.planning,
  ];

  @override
  void initState() {
    super.initState();
    _recomputeBuckets();
  }

  @override
  void didUpdateWidget(covariant ProfileScoreDistributionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scores != widget.scores ||
        oldWidget.entries != widget.entries ||
        oldWidget.scoreFormat != widget.scoreFormat) {
      _recomputeBuckets();
    }
  }

  void _recomputeBuckets() {
    _buckets = ProfileStatsAnalytics.buildScoreBuckets(
      apiScores: widget.scores,
      entries: widget.entries,
      scoreFormat: widget.scoreFormat,
    );
  }

  @override
  Widget build(BuildContext context) {
    final buckets = _buckets;
    final nonZeroBuckets = buckets.where((b) => b.totalCount > 0).toList();
    if (nonZeroBuckets.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    var peak = nonZeroBuckets.first;
    for (final b in nonZeroBuckets) {
      if (b.totalCount > peak.totalCount) peak = b;
    }
    final maxCount = peak.totalCount;
    final selected = nonZeroBuckets.firstWhere(
      (b) => b.bucket == _selectedBucket,
      orElse: () => peak,
    );

    final totalCount = nonZeroBuckets.fold<int>(
      0,
      (sum, b) => sum + b.totalCount,
    );

    final expandable = nonZeroBuckets.length > 1;
    final expanded = expandable && _expanded;

    const barTrackHeight = 76.0;

    return SolidBlock(
      header: StatsBlockHeader(
        title: context.l10n.scoreDistribution,
        expanded: expanded,
        onToggle: expandable
            ? () => setState(() => _expanded = !_expanded)
            : null,
      ),
      padding: StatsBlockHeader.blockPadding(expandable: expandable),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: buckets.map((b) {
              final isSelected = b == selected;
              final barHeight = b.totalCount <= 0
                  ? 0.0
                  : (barTrackHeight * (b.totalCount / maxCount)).clamp(
                      10.0,
                      barTrackHeight,
                    );

              return Expanded(
                child: Semantics(
                  button: b.totalCount > 0,
                  selected: isSelected,
                  child: InkWell(
                    onTap: b.totalCount == 0
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedBucket = b.bucket);
                          },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              b.totalCount == 0 ? '' : '${b.totalCount}',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: b.totalCount == 0
                                    ? AppTheme.textMuted.withValues(alpha: 0.45)
                                    : (isSelected
                                          ? AppTheme.textPrimary
                                          : AppTheme.textMuted),
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: barTrackHeight,
                            width: double.infinity,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                height: barHeight > 0 ? barHeight : 3,
                                decoration: BoxDecoration(
                                  color: b.totalCount == 0
                                      ? AppTheme.surfaceCard
                                      : isSelected
                                      ? scheme.primary
                                      : scheme.primary.withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${b.bucket}',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isSelected
                                    ? scheme.primary
                                    : AppTheme.textSecondary,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: expanded
                ? _table(context, nonZeroBuckets, selected)
                : ChartReadout(
                    title: context.l10n.duoScoreName(selected.bucket),
                    note: selected.statusCounts.isEmpty
                        ? context.l10n.statsShareOfScores(
                            (selected.totalCount / totalCount * 100).round(),
                          )
                        : [
                            for (final status in _statusOrder)
                              if ((selected.statusCounts[status] ?? 0) > 0)
                                '${status.labelFor(context.l10n, widget.mediaType)} ${selected.statusCounts[status]}',
                          ].join(' · '),
                    values: [
                      (
                        text: formatStatsInt(context.l10n, selected.totalCount),
                        label: context.l10n.titlesUnit(selected.totalCount),
                        color: scheme.primary,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// One column per status that has scores, or the hours (chapters) when the
  /// list entries aren't loaded.
  Widget _table(
    BuildContext context,
    List<ScoreBucketBreakdown> buckets,
    ScoreBucketBreakdown selected,
  ) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final isAnime = widget.mediaType == MediaType.anime;
    final statuses = [
      for (final status in _statusOrder)
        if (buckets.any((b) => (b.statusCounts[status] ?? 0) > 0)) status,
    ];

    return StatsTable(
      labelHeader: l10n.score,
      labelFlex: statuses.isEmpty ? 20 : 7,
      headers: statuses.isEmpty
          ? [l10n.duoTitles, isAnime ? l10n.statsHours : l10n.chapters]
          : [
              for (final status in statuses)
                status.labelFor(l10n, widget.mediaType),
              l10n.total,
            ],
      rows: [
        for (final b in buckets)
          (
            label: '${b.bucket}',
            dot: null,
            selected: b == selected,
            cells: statuses.isEmpty
                ? [
                    statsCountCell(l10n, b.totalCount),
                    statsEffortCell(
                      l10n,
                      mediaType: widget.mediaType,
                      minutesWatched: b.minutesWatched,
                      chaptersRead: b.chaptersRead,
                    ),
                  ]
                : [
                    for (final status in statuses)
                      (b.statusCounts[status] ?? 0) > 0
                          ? (
                              text: '${b.statusCounts[status]}',
                              color: statsStatusColor(status, scheme),
                              bold: false,
                            )
                          : (text: '–', color: AppTheme.textMuted, bold: false),
                    statsCountCell(l10n, b.totalCount),
                  ],
          ),
      ],
    );
  }
}
