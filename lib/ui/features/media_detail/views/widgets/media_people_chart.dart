import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/chart_readout.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_controls.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

typedef PeopleCount = ({String label, int count});

/// How AniList's users split over [items]: a chart, the selected item (at
/// first the largest) read below it and, with [labelHeader], a small button
/// that swaps that for a table.
class MediaPeopleChart extends StatefulWidget {
  const MediaPeopleChart({
    super.key,
    required this.title,
    required this.items,
    required this.shareOf,
    required this.chart,
    this.nameOf,
    this.labelHeader,
  });

  final String title;

  /// What the items are, over the table's first column; null has no table.
  final String? labelHeader;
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

  Widget _tableButton(AppLocalizations l10n) => IconButton(
    onPressed: () {
      HapticFeedback.selectionClick();
      setState(() => _expanded = !_expanded);
    },
    icon: const Icon(AppIcons.customList),
    iconSize: 19,
    color: AppTheme.textSecondary,
    tooltip: _expanded ? l10n.showAsChart : l10n.showAsTable,
    style: IconButton.styleFrom(
      minimumSize: const Size.square(44),
      padding: EdgeInsets.zero,
      alignment: Alignment.centerRight,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = widget.items;
    final labelHeader = widget.labelHeader;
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
      header: labelHeader == null
          ? StatsBlockHeader(title: widget.title)
          : Row(
              children: [
                Expanded(child: StatsBlockHeader(title: widget.title)),
                _tableButton(l10n),
              ],
            ),
      padding: StatsBlockHeader.blockPadding(expandable: labelHeader != null),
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
            child: _expanded && labelHeader != null
                ? StatsTable(
                    labelHeader: labelHeader,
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
