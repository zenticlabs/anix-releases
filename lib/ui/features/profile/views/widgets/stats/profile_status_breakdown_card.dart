import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/chart_readout.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_controls.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// How the list splits by status: one bar and a legend with the counts, which
/// selects the status read below (share, hours or chapters, mean score).
/// "See all" turns the legend into a table with those numbers for each one.
class ProfileStatusBreakdownCard extends StatefulWidget {
  const ProfileStatusBreakdownCard({
    super.key,
    required this.statuses,
    required this.mediaType,
  });

  final List<StatusStat> statuses;
  final MediaType mediaType;

  @override
  State<ProfileStatusBreakdownCard> createState() =>
      _ProfileStatusBreakdownCardState();
}

class _ProfileStatusBreakdownCardState
    extends State<ProfileStatusBreakdownCard> {
  /// The tapped status; until then, the first one shown.
  String? _selectedStatus;
  bool _expanded = false;

  static const List<String> _displayOrder = [
    'COMPLETED',
    'CURRENT',
    'REPEATING',
    'PLANNING',
    'PAUSED',
    'DROPPED',
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final segments = <StatusStat>[
      for (final key in _displayOrder)
        ...widget.statuses.where((s) => s.status == key && s.count > 0),
    ];
    if (segments.isEmpty) return const SizedBox.shrink();

    final total = segments.fold<int>(0, (sum, s) => sum + s.count);
    final selected = segments.firstWhere(
      (s) => s.status == _selectedStatus,
      orElse: () => segments.first,
    );

    final expandable = segments.length > 1;
    final expanded = expandable && _expanded;

    Widget legend(StatusStat stat) => Expanded(
      child: _StatusLegend(
        stat: stat,
        mediaType: widget.mediaType,
        selected: stat == selected,
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selectedStatus = stat.status);
        },
      ),
    );

    return SolidBlock(
      header: StatsBlockHeader(
        title: l10n.listStatus,
        expanded: expanded,
        onToggle: expandable
            ? () => setState(() => _expanded = !_expanded)
            : null,
      ),
      padding: StatsBlockHeader.blockPadding(expandable: expandable),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 18,
            child: Row(
              children: [
                for (var i = 0; i < segments.length; i++) ...[
                  if (i > 0) const SizedBox(width: 2),
                  Expanded(
                    // Tiny shares stay visible: at least ~1% of the bar.
                    flex: math.max(segments[i].count * 100, total),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      height: !expanded && segments[i] == selected ? 18 : 10,
                      decoration: BoxDecoration(
                        color: statsStatusColorForApi(
                          segments[i].status,
                          scheme,
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: expanded
                ? StatsTable(
                    labelHeader: l10n.status,
                    headers: statsTableHeaders(l10n, widget.mediaType),
                    rows: [
                      for (final s in segments)
                        (
                          label: statsStatusLabelForApi(
                            l10n,
                            s.status,
                            widget.mediaType,
                          ),
                          dot: statsStatusColorForApi(s.status, scheme),
                          selected: false,
                          cells: statsTableCells(
                            l10n,
                            mediaType: widget.mediaType,
                            count: s.count,
                            minutesWatched: s.minutesWatched,
                            chaptersRead: s.chaptersRead,
                            meanScore: s.meanScore,
                          ),
                        ),
                    ],
                  )
                : Column(
                    children: [
                      const SizedBox(height: 6),
                      for (var i = 0; i < segments.length; i += 2)
                        Row(
                          children: [
                            legend(segments[i]),
                            const SizedBox(width: 24),
                            if (i + 1 < segments.length)
                              legend(segments[i + 1])
                            else
                              const Spacer(),
                          ],
                        ),
                      ChartReadout(
                        title: statsStatusLabelForApi(
                          l10n,
                          selected.status,
                          widget.mediaType,
                        ),
                        note: l10n.statsShareOfList(
                          (selected.count / total * 100).round(),
                        ),
                        values: statsReadoutValues(
                          context,
                          mediaType: widget.mediaType,
                          count: selected.count,
                          minutesWatched: selected.minutesWatched,
                          chaptersRead: selected.chaptersRead,
                          meanScore: selected.meanScore,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatusLegend extends StatelessWidget {
  const _StatusLegend({
    required this.stat,
    required this.mediaType,
    required this.selected,
    required this.onTap,
  });

  final StatusStat stat;
  final MediaType mediaType;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: statsStatusColorForApi(stat.status, scheme),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  statsStatusLabelForApi(context.l10n, stat.status, mediaType),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                formatStatsInt(context.l10n, stat.count),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
