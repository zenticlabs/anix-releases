import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A bar per score with its count above; a tap selects it.
class StatsScoreBars extends StatelessWidget {
  const StatsScoreBars({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<({String label, int count, String countText})> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const double _trackHeight = 76;

  @override
  Widget build(BuildContext context) {
    var most = 1;
    for (final item in items) {
      if (item.count > most) most = item.count;
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < items.length; i++)
          Expanded(child: _bar(context, i, most)),
      ],
    );
  }

  Widget _bar(BuildContext context, int index, int most) {
    final scheme = Theme.of(context).colorScheme;
    final item = items[index];
    final isSelected = index == selectedIndex;
    final isEmpty = item.count <= 0;
    return Semantics(
      button: !isEmpty,
      selected: isSelected,
      child: InkWell(
        onTap: isEmpty
            ? null
            : () {
                HapticFeedback.selectionClick();
                onSelect(index);
              },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  isEmpty ? '' : item.countText,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                    color: isSelected
                        ? AppTheme.textPrimary
                        : AppTheme.textMuted,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: _trackHeight,
                width: double.infinity,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: isEmpty
                        ? 3
                        : (_trackHeight * item.count / most).clamp(
                            10.0,
                            _trackHeight,
                          ),
                    decoration: BoxDecoration(
                      color: isEmpty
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
                  item.label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? scheme.primary : AppTheme.textSecondary,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
