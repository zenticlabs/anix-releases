import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/chart_readout.dart';
import 'package:anix/ui/core/widgets/radar_chart.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_bubble_chart.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_controls.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_donut_chart.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// An item of [ProfileTopPicksCard]: how many titles, and their mean score on
/// the 0–100 scale (0 when unknown).
typedef TopPick = ({String label, int count, double meanScore});

/// How a tab draws its picks: how much × how well liked, parts of a whole, or
/// many independent items.
enum TopPicksChart { radar, donut, bubbles }

/// A tab of [ProfileTopPicksCard], its picks sorted by count.
typedef TopPicksCategory = ({
  String label,
  TopPicksChart chart,
  List<TopPick> picks,
});

/// What the list is made of, one tab per [categories] (genres, source,
/// formats, studios): the chart that suits each one, all in the same frame
/// (chart, caption, the selected item's numbers), or bars when a tab has too
/// little data for its chart. "See all" lists every pick, also the ones the
/// chart has no room for.
class ProfileTopPicksCard extends StatefulWidget {
  const ProfileTopPicksCard({
    super.key,
    required this.title,
    required this.categories,
    this.countLegend,
    this.meanLegend,
  });

  final String title;

  /// Never empty, and none without picks.
  final List<TopPicksCategory> categories;

  /// What the radar's two shapes are; by default "titles" and "mean score".
  final String? countLegend;
  final String? meanLegend;

  @override
  State<ProfileTopPicksCard> createState() => _ProfileTopPicksCardState();
}

class _ProfileTopPicksCardState extends State<ProfileTopPicksCard> {
  int _tab = 0;
  int _selected = 0;
  bool _expanded = false;

  static const int _barCount = 6;
  static const int _radarCount = 6;

  void _select(int index) {
    HapticFeedback.selectionClick();
    setState(() => _selected = index);
  }

  /// How many of the picks go in the chart; 0 when bars suit them better.
  int _chartedCount(TopPicksCategory category) {
    final picks = category.picks;
    switch (category.chart) {
      case TopPicksChart.radar:
        final top = picks.take(_radarCount);
        return top.length >= RadarChart.minAxes &&
                top.every((p) => p.meanScore > 0)
            ? top.length
            : 0;
      case TopPicksChart.donut:
        return picks.length;
      case TopPicksChart.bubbles:
        return picks.length >= StatsBubbleChart.minItems
            ? picks.length.clamp(0, StatsBubbleChart.maxItems)
            : 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = _tab.clamp(0, widget.categories.length - 1);
    final category = widget.categories[tab];
    final picks = category.picks;
    final charted = _chartedCount(category);
    final bars = charted > 0 ? const <TopPick>[] : picks.take(_barCount);
    final expandable = picks.length > (charted > 0 ? 1 : _barCount);
    final expanded = expandable && _expanded;
    final selected = charted > 0 ? _selected.clamp(0, charted - 1) : null;
    final maxCount = picks.fold<int>(1, (m, p) => p.count > m ? p.count : m);
    final hasMeans = picks.any((p) => p.meanScore > 0);

    return SolidBlock(
      header: StatsBlockHeader(
        title: widget.title,
        expanded: expanded,
        onToggle: expandable
            ? () => setState(() => _expanded = !_expanded)
            : null,
      ),
      padding: StatsBlockHeader.blockPadding(expandable: expandable),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UnderlineTabs(
            tabs: [for (final c in widget.categories) UnderlineTab(c.label)],
            selectedIndex: tab,
            onSelect: (index) => setState(() {
              _tab = index;
              _selected = 0;
            }),
          ),
          const SizedBox(height: 8),
          if (charted > 0)
            ..._chart(
              context,
              category.chart,
              picks.take(charted).toList(),
              selected!,
            ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: expanded
                ? StatsTable(
                    labelHeader: category.label,
                    headers: [
                      context.l10n.duoTitles,
                      if (hasMeans) context.l10n.meanScore,
                    ],
                    rows: [
                      for (final (i, pick) in picks.indexed)
                        (
                          label: pick.label,
                          dot: null,
                          selected: i == selected,
                          cells: [
                            statsCountCell(context.l10n, pick.count),
                            if (hasMeans) statsMeanCell(pick.meanScore),
                          ],
                        ),
                    ],
                  )
                : selected != null
                ? _readout(
                    context,
                    picks.take(charted).toList(),
                    selected,
                    hasMeans,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final pick in bars)
                        _PickBar(
                          pick: pick,
                          fraction: pick.count / maxCount,
                          showMean: hasMeans,
                        ),
                      const SizedBox(height: 4),
                      Text(
                        hasMeans
                            ? '${context.l10n.titlesLower} · ${context.l10n.meanScoreLower}'
                            : context.l10n.titlesLower,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _chart(
    BuildContext context,
    TopPicksChart chart,
    List<TopPick> picks,
    int selected,
  ) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final (:low, :high) = _meanRange(picks);
    final height = RadarChart.heightOf(context);

    return [
      switch (chart) {
        TopPicksChart.radar => RadarChart(
          firstColor: scheme.primary,
          secondColor: scheme.secondary,
          selectedIndex: selected,
          onSelect: _select,
          axes: [
            for (final p in picks)
              (
                label: p.label,
                caption: formatStatsInt(l10n, p.count),
                first: p.count / picks.first.count,
                // Means sit close together, so they're compared with each
                // other: the lowest is at 40%, the highest at the edge.
                second: high > low
                    ? 0.4 + 0.6 * (p.meanScore - low) / (high - low)
                    : 1,
              ),
          ],
        ),
        TopPicksChart.donut => StatsDonutChart(
          items: [for (final p in picks) (label: p.label, count: p.count)],
          selectedIndex: selected,
          onSelect: _select,
          minHeight: height,
        ),
        TopPicksChart.bubbles => StatsBubbleChart(
          items: picks,
          selectedIndex: selected,
          onSelect: _select,
          height: height,
        ),
      },
      const SizedBox(height: 8),
      _ChartLegend(
        children: switch (chart) {
          TopPicksChart.radar => [
            _LegendKey(
              colors: [scheme.primary],
              label: widget.countLegend ?? l10n.titlesLower,
            ),
            _LegendKey(
              colors: [scheme.secondary],
              label: widget.meanLegend ?? l10n.meanScoreLower,
            ),
          ],
          TopPicksChart.donut => [_LegendKey(label: l10n.statsShareOfTotal)],
          TopPicksChart.bubbles => [
            _LegendKey(label: l10n.statsBubbleSize),
            if (high > low)
              _LegendKey(
                colors: StatsBubbleChart.scale(scheme),
                label: l10n.score,
              ),
          ],
        },
      ),
    ];
  }

  Widget _readout(
    BuildContext context,
    List<TopPick> picks,
    int selected,
    bool hasMeans,
  ) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final pick = picks[selected];
    final (:low, :high) = _meanRange(picks);
    final note = selected == 0
        ? widget.title
        : high > low && pick.meanScore == high
        ? l10n.statsHighestMean
        : high > low && pick.meanScore == low
        ? l10n.statsLowestMean
        : l10n.statsRankByTitles(selected + 1);

    return ChartReadout(
      title: pick.label,
      note: note,
      values: [
        (
          text: formatStatsInt(l10n, pick.count),
          label: l10n.titlesLower,
          color: scheme.primary,
        ),
        if (hasMeans)
          (
            text: pick.meanScore > 0 ? ScoreScale.text(pick.meanScore) : '–',
            label: l10n.meanScoreLower,
            color: scheme.secondary,
          ),
      ],
    );
  }

  /// The lowest and highest known mean scores (0 when none is known).
  ({double low, double high}) _meanRange(List<TopPick> picks) {
    final means = [
      for (final p in picks)
        if (p.meanScore > 0) p.meanScore,
    ]..sort();
    return means.isEmpty
        ? (low: 0, high: 0)
        : (low: means.first, high: means.last);
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 20,
    runSpacing: 4,
    children: children,
  );
}

/// [label] beside a line in the color it explains (a gradient for a scale).
class _LegendKey extends StatelessWidget {
  const _LegendKey({required this.label, this.colors = const []});

  final String label;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (colors.isNotEmpty) ...[
          Container(
            width: colors.length > 1 ? 40 : 14,
            height: 5,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: LinearGradient(
                colors: colors.length > 1
                    ? colors
                    : [colors.first, colors.first],
              ),
            ),
          ),
          const SizedBox(width: 7),
        ],
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _PickBar extends StatelessWidget {
  const _PickBar({
    required this.pick,
    required this.fraction,
    required this.showMean,
  });

  final TopPick pick;
  final double fraction;
  final bool showMean;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget number(String text, double width, TextStyle style) => SizedBox(
      width: width,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Text(text, style: style),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            flex: 10,
            child: Text(
              pick.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 13,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: fraction.clamp(0.03, 1.0),
                minHeight: 8,
                backgroundColor: AppTheme.surfaceCard,
                valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
              ),
            ),
          ),
          const SizedBox(width: 8),
          number(
            formatStatsInt(context.l10n, pick.count),
            30,
            const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
          if (showMean) ...[
            const SizedBox(width: 8),
            number(
              pick.meanScore > 0 ? ScoreScale.text(pick.meanScore) : '–',
              32,
              const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
