import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/active_filter_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A filter in use: what it reads and what takes it out.
typedef ActiveFilter = ({String label, Color color, VoidCallback onRemove});

/// Every filter over a list on one line that scrolls sideways, however many
/// they are, then "Clear all".
class ActiveFilterRow extends StatelessWidget {
  const ActiveFilterRow({
    super.key,
    required this.filters,
    required this.onClear,
    this.pageInset = 0,
  });

  final List<ActiveFilter> filters;
  final VoidCallback onClear;

  /// The page's side padding around this row, which it scrolls over to reach
  /// the screen's edges.
  final double pageInset;

  static const double _height = 32;
  static const double _inset = 16;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: LayoutBuilder(
        builder: (context, constraints) => OverflowBox(
          maxWidth: constraints.maxWidth + 2 * pageInset,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: _inset),
            scrollDirection: Axis.horizontal,
            children: [
              for (final filter in filters) ...[
                ActiveFilterPill(
                  label: filter.label,
                  color: filter.color,
                  onRemove: () {
                    HapticFeedback.selectionClick();
                    filter.onRemove();
                  },
                ),
                const SizedBox(width: 6),
              ],
              ActionChip(
                label: Text(context.l10n.clearAll),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                labelStyle: const TextStyle(
                  fontSize: 11.5,
                  color: AppTheme.textSecondary,
                ),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onClear();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
