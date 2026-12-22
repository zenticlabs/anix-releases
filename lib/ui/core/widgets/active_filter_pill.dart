import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:flutter/material.dart';

/// A filter in use over a list; a tap removes it.
class ActiveFilterPill extends StatelessWidget {
  const ActiveFilterPill({
    super.key,
    required this.label,
    required this.color,
    required this.onRemove,
  });

  final String label;
  final Color color;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: Text(label),
      deleteIcon: Icon(AppIcons.close, size: 15, color: color),
      onDeleted: onRemove,
      onPressed: onRemove,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      backgroundColor: color.withValues(alpha: 0.14),
      side: BorderSide(color: color.withValues(alpha: 0.35)),
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }
}
