import 'dart:math' as math;

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:flutter/material.dart';

/// Parts of a whole: a ring with the selected share in the middle, beside the
/// list of items, which selects them.
class StatsDonutChart extends StatelessWidget {
  const StatsDonutChart({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.minHeight,
    this.legendFlex = 9,
    this.colors,
  });

  final List<({String label, int count})> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final double minHeight;

  /// Width of the list against 11 for the ring; more for long names.
  final int legendFlex;

  /// One per item, when they mean something; else shades of the accent.
  final List<Color>? colors;

  static List<Color> _colors(Color primary) => [
    primary,
    Color.lerp(primary, AppTheme.amoledBlack, 0.35)!,
    Color.lerp(primary, AppTheme.textPrimary, 0.5)!,
    AppTheme.textMuted,
    AppTheme.textSecondary,
    Color.lerp(primary, AppTheme.amoledBlack, 0.6)!,
    AppTheme.textPrimary,
  ];

  @override
  Widget build(BuildContext context) {
    final colors =
        this.colors ?? _colors(Theme.of(context).colorScheme.primary);
    final total = items.fold<int>(0, (sum, item) => sum + item.count);
    final share = items[selectedIndex].count / math.max(1, total) * 100;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Row(
        children: [
          Expanded(
            flex: 11,
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: _DonutPainter(
                  counts: [for (final item in items) item.count],
                  colors: colors,
                  selectedIndex: selectedIndex,
                ),
                child: Center(
                  child: FractionallySizedBox(
                    widthFactor: 0.56,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        share < 1 ? '<1%' : '${share.round()}%',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: legendFlex,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++)
                  _LegendRow(
                    label: items[i].label,
                    count: formatStatsShort(context.l10n, items[i].count),
                    color: colors[i % colors.length],
                    selected: i == selectedIndex,
                    onTap: () => onSelect(i),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.label,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String count;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 13.5,
      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
      color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
      fontFeatures: AppTheme.tabularFigures,
    );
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
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 56),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(count, style: style),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.counts,
    required this.colors,
    required this.selectedIndex,
  });

  final List<int> counts;
  final List<Color> colors;
  final int selectedIndex;

  static const double _selectedWidth = 26;

  @override
  void paint(Canvas canvas, Size size) {
    final total = counts.fold<int>(0, (a, b) => a + b);
    if (total == 0) return;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.shortestSide - _selectedWidth) / 2,
    );
    var start = -math.pi / 2;
    for (var i = 0; i < counts.length; i++) {
      final sweep = counts[i] / total * 2 * math.pi;
      final gap = counts.length == 1 ? 0.0 : math.min(0.02, sweep / 4);
      canvas.drawArc(
        rect,
        start + gap,
        sweep - 2 * gap,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == selectedIndex ? _selectedWidth : 17
          ..color = colors[i % colors.length],
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.selectedIndex != selectedIndex ||
      old.counts != counts ||
      old.colors != colors;
}
