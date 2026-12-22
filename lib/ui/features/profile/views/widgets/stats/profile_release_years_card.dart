import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/chart_readout.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/release_years_area_painter.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_controls.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Titles per release year as a curve. Touching it selects the year read
/// below, at first the one with the most titles; "See all" lists the top years.
class ProfileReleaseYearsCard extends StatefulWidget {
  const ProfileReleaseYearsCard({
    super.key,
    required this.years,
    required this.mediaType,
  });

  final List<ReleaseYearStat> years;
  final MediaType mediaType;

  @override
  State<ProfileReleaseYearsCard> createState() =>
      _ProfileReleaseYearsCardState();
}

class _ProfileReleaseYearsCardState extends State<ProfileReleaseYearsCard> {
  int? _selectedYear;
  bool _expanded = false;

  static const int _tableCount = 10;

  static const double _chartLeftPad = 32.0;
  static const double _chartRightPad = 10.0;

  void _selectByDx(
    double localX,
    double totalWidth,
    List<ReleaseYearStat> displayList,
  ) {
    if (displayList.isEmpty) return;
    final chartW = math.max(1.0, totalWidth - _chartLeftPad - _chartRightPad);
    final firstYear = displayList.first.releaseYear;
    final lastYear = displayList.last.releaseYear;
    final span = math.max(1, lastYear - firstYear);
    final t = ((localX - _chartLeftPad) / chartW).clamp(0.0, 1.0);
    final targetYear = firstYear + t * span;

    var closest = displayList.first;
    var bestDist = (closest.releaseYear - targetYear).abs();
    for (final y in displayList.skip(1)) {
      final d = (y.releaseYear - targetYear).abs();
      if (d < bestDist) {
        bestDist = d;
        closest = y;
      }
    }

    if (_selectedYear != closest.releaseYear) {
      HapticFeedback.selectionClick();
      setState(() => _selectedYear = closest.releaseYear);
    }
  }

  List<int> _xAxisTicks(List<ReleaseYearStat> displayList) {
    if (displayList.isEmpty) return const [];
    final first = displayList.first.releaseYear;
    final last = displayList.last.releaseYear;
    if (first == last) return [first];
    if (last - first <= 4) {
      return [
        first,
        if (last - first >= 2) first + ((last - first) ~/ 2),
        last,
      ];
    }
    const tickCount = 4;
    final result = <int>[];
    for (var i = 0; i < tickCount; i++) {
      final yr = first + (((last - first) * i) / (tickCount - 1)).round();
      if (result.isEmpty || result.last != yr) {
        result.add(yr);
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final ordered = List<ReleaseYearStat>.of(widget.years)
      ..sort((a, b) => a.releaseYear.compareTo(b.releaseYear));
    if (ordered.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final displayList = ordered;

    final accent = scheme.primary;

    var peak = displayList.first;
    for (final y in displayList) {
      if (y.count > peak.count) peak = y;
    }

    ReleaseYearStat activeStat = peak;
    if (_selectedYear != null) {
      for (final y in displayList) {
        if (y.releaseYear == _selectedYear) {
          activeStat = y;
          break;
        }
      }
    }

    final xTicks = _xAxisTicks(displayList);
    final rank =
        1 + displayList.where((y) => y.count > activeStat.count).length;

    final expandable = displayList.length > 1;
    final expanded = expandable && _expanded;

    return SolidBlock(
      header: StatsBlockHeader(
        title: context.l10n.releaseYears,
        expanded: expanded,
        onToggle: expandable
            ? () => setState(() => _expanded = !_expanded)
            : null,
      ),
      padding: StatsBlockHeader.blockPadding(expandable: expandable),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => _selectByDx(
                  d.localPosition.dx,
                  constraints.maxWidth,
                  displayList,
                ),
                onHorizontalDragStart: (d) => _selectByDx(
                  d.localPosition.dx,
                  constraints.maxWidth,
                  displayList,
                ),
                onHorizontalDragUpdate: (d) => _selectByDx(
                  d.localPosition.dx,
                  constraints.maxWidth,
                  displayList,
                ),
                child: SizedBox(
                  height: 138,
                  width: double.infinity,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      isComplex: true,
                      painter: ReleaseYearsAreaPainter(
                        years: displayList,
                        activeYear: activeStat.releaseYear,
                        accent: accent,
                        leftPad: _chartLeftPad,
                        rightPad: _chartRightPad,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.only(
              left: _chartLeftPad,
              right: _chartRightPad,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final yr in xTicks)
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$yr',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: yr == activeStat.releaseYear
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: yr == activeStat.releaseYear
                                ? accent
                                : AppTheme.textMuted,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: expanded
                ? _table(context, displayList, activeStat)
                : ChartReadout(
                    title: '${activeStat.releaseYear}',
                    note: rank == 1
                        ? context.l10n.statsPeakYear
                        : context.l10n.statsRankByTitles(rank),
                    values: statsReadoutValues(
                      context,
                      mediaType: widget.mediaType,
                      count: activeStat.count,
                      minutesWatched: activeStat.minutesWatched,
                      chaptersRead: activeStat.chaptersRead,
                      meanScore: activeStat.meanScore,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// The years with the most titles, plus the one touched when it isn't one
  /// of them.
  Widget _table(
    BuildContext context,
    List<ReleaseYearStat> years,
    ReleaseYearStat active,
  ) {
    final l10n = context.l10n;
    final ranked = List.of(years)
      ..sort((a, b) {
        final byCount = b.count.compareTo(a.count);
        return byCount != 0 ? byCount : b.releaseYear.compareTo(a.releaseYear);
      });
    final top = ranked.take(_tableCount).toList();
    if (!top.contains(active)) top.add(active);

    return StatsTable(
      labelHeader: l10n.year,
      headers: statsTableHeaders(l10n, widget.mediaType),
      rows: [
        for (final y in top)
          (
            label: '${y.releaseYear}',
            dot: null,
            selected: y == active,
            cells: statsTableCells(
              l10n,
              mediaType: widget.mediaType,
              count: y.count,
              minutesWatched: y.minutesWatched,
              chaptersRead: y.chaptersRead,
              meanScore: y.meanScore,
            ),
          ),
      ],
    );
  }
}
