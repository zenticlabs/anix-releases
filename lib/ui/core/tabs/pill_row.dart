import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:flutter/material.dart';

/// A row of [PillTab]s that scrolls sideways.
class PillRow extends StatelessWidget {
  const PillRow({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
    child: Row(
      children: [
        for (final (i, label) in labels.indexed)
          PillTab(
            label: label,
            active: i == selected,
            onTap: () => onSelect(i),
          ),
      ],
    ),
  );
}
