import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A number of [StatsTable]; without a color it reads as secondary text.
typedef StatsTableCell = ({String text, Color? color, bool bold});

/// A row of [StatsTable]: its name (with the color it has on the chart, if
/// any) and one cell per value column. The one picked on the chart is
/// [selected].
typedef StatsTableRow = ({
  String label,
  Color? dot,
  bool selected,
  List<StatsTableCell> cells,
});

/// Every item of a stats chart at once, in place of its readout: plain rows
/// under a hairline, the numbers in columns of the same width.
class StatsTable extends StatelessWidget {
  const StatsTable({
    super.key,
    required this.labelHeader,
    required this.headers,
    required this.rows,
    this.labelFlex = 20,
  });

  final String labelHeader;

  /// One per value column.
  final List<String> headers;
  final List<StatsTableRow> rows;

  /// Width of the name column against [_valueFlex] for each value column.
  final int labelFlex;

  static const int _valueFlex = 11;

  Widget _line({required Widget label, required List<Widget> values}) => Row(
    children: [
      Expanded(flex: labelFlex, child: label),
      for (final value in values)
        Expanded(
          flex: _valueFlex,
          child: Padding(
            padding: const EdgeInsets.only(left: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: value,
            ),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    // Many columns: small enough for long names not to shrink on their own.
    final headerStyle = TextStyle(
      fontSize: headers.length > 3 ? 10 : 11.5,
      color: AppTheme.textMuted,
    );

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: Column(
        children: [
          _line(
            label: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(labelHeader, style: headerStyle),
            ),
            values: [for (final h in headers) Text(h, style: headerStyle)],
          ),
          const SizedBox(height: 3),
          for (final row in rows)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7.5),
                child: _line(
                  label: Row(
                    children: [
                      if (row.dot != null) ...[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: row.dot,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          row.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: row.selected
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: row.selected ? accent : AppTheme.textPrimary,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ),
                    ],
                  ),
                  values: [
                    for (final cell in row.cells)
                      Text(
                        cell.text,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: cell.bold
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: cell.color ?? AppTheme.textSecondary,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
