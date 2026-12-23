import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/chart_readout.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_controls.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_table.dart';
import 'package:flutter/material.dart';

typedef PeopleCount = ({String label, int count});

/// How AniList's users split over [items]: a chart, the selected item (at
/// first the largest) read below it, and "See all" for the table.
class MediaPeopleChart extends StatefulWidget {
  const MediaPeopleChart({
    super.key,
    required this.title,
    required this.labelHeader,
    required this.items,
    required this.shareOf,
    required this.chart,
    this.nameOf,
  });

  final String title;
  final String labelHeader;
  final List<PeopleCount> items;

  /// "62% of the lists" from "62%".
  final String Function(String percent) shareOf;

  /// The full name of an item from its label on the chart.
  final String Function(String label)? nameOf;
  final Widget Function(
    List<PeopleCount> items,
    int selectedIndex,
    ValueChanged<int> onSelect,
  )
  chart;

  @override
  State<MediaPeopleChart> createState() => _MediaPeopleChartState();
}

class _MediaPeopleChartState extends State<MediaPeopleChart> {
  /// The tapped item; until then, the largest.
  int? _selected;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = widget.items;
    var total = 0;
    var largest = 0;
    for (var i = 0; i < items.length; i++) {
      total += items[i].count;
      if (items[i].count > items[largest].count) largest = i;
    }
    final tapped = _selected;
    final selected = tapped != null && tapped < items.length ? tapped : largest;

    String percent(int count) {
      final share = total == 0 ? 0 : count / total * 100;
      return count > 0 && share < 1 ? '<1%' : '${share.round()}%';
    }

    final current = items[selected];
    return SolidBlock(
      header: StatsBlockHeader(
        title: widget.title,
        expanded: _expanded,
        onToggle: () => setState(() => _expanded = !_expanded),
      ),
      padding: StatsBlockHeader.blockPadding(expandable: true),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.chart(
            items,
            selected,
            (index) => setState(() => _selected = index),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _expanded
                ? StatsTable(
                    labelHeader: widget.labelHeader,
                    headers: [l10n.mediaPeopleHeader, l10n.mediaShare],
                    rows: [
                      for (final (index, item) in items.indexed)
                        (
                          label: item.label,
                          dot: null,
                          selected: index == selected,
                          cells: [
                            statsCountCell(l10n, item.count),
                            (
                              text: percent(item.count),
                              color: null,
                              bold: false,
                            ),
                          ],
                        ),
                    ],
                  )
                : ChartReadout(
                    title: widget.nameOf?.call(current.label) ?? current.label,
                    note: widget.shareOf(percent(current.count)),
                    values: [
                      (
                        text: formatStatsInt(l10n, current.count),
                        label: l10n.mediaPeople(current.count),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
