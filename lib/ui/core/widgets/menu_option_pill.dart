import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Standardized popup menu row matching AniX's obsidian selection pill style.
class MenuOptionPill extends StatelessWidget {
  const MenuOptionPill({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.accent,
    this.trailingIcon,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color accent;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? accent.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            selected ? AppIcons.radioOn : AppIcons.radioOff2,
            size: 19,
            color: selected ? accent : AppTheme.textMuted,
          ),
          const SizedBox(width: 12),
          Icon(
            icon,
            size: 18,
            color: selected ? accent : AppTheme.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
              ),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(trailingIcon, size: 14, color: accent),
            ),
          ],
        ],
      ),
    );
  }
}
