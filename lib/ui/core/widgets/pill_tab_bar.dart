import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A row of pills that switches the sections of a page; the current one is
/// light, like a selected chip.
class PillTabBar extends StatelessWidget {
  const PillTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelect,
    this.fills = false,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  /// Whether the pills share the whole width; otherwise they are centered.
  final bool fills;

  @override
  Widget build(BuildContext context) {
    // Shrinks as a whole at big text sizes instead of cutting a label.
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              for (final (index, label) in tabs.indexed)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: fills
                        ? (constraints.maxWidth - 8 * (tabs.length - 1)) /
                              tabs.length
                        : 0,
                  ),
                  child: PillTab(
                    label: label,
                    active: index == selectedIndex,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelect(index);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
