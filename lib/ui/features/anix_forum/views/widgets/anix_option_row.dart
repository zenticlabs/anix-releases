import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One choice in a sheet of the forum: an [icon] or a dot of [color], its
/// name and what it means.
class AniXOptionRow extends StatelessWidget {
  const AniXOptionRow({
    super.key,
    required this.label,
    required this.onTap,
    this.hint = '',
    this.icon,
    this.color,
    this.isSelected = false,
  });

  final String label;
  final VoidCallback? onTap;
  final String hint;
  final IconData? icon;
  final Color? color;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final onTap = this.onTap;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? accent.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap();
                },
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: color == null ? 52 : 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  if (icon case final icon?) ...[
                    Icon(
                      icon,
                      size: 21,
                      color: isSelected ? accent : AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 14),
                  ],
                  if (color case final color?)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 14),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        if (hint.isNotEmpty)
                          Text(
                            hint,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Icon(AppIcons.checkCircle, size: 20, color: accent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
