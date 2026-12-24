import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// "Activities" title with the pill that opens/closes the status composer.
class FeedActivitiesHeader extends StatelessWidget {
  const FeedActivitiesHeader({
    super.key,
    required this.composerExpanded,
    required this.onToggleComposer,
  });

  final bool composerExpanded;
  final VoidCallback onToggleComposer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = composerExpanded ? scheme.primary : AppTheme.textPrimary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.activities,
              style: AppTheme.sectionTitleStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onToggleComposer,
            borderRadius: BorderRadius.circular(999),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: composerExpanded
                    ? scheme.primary.withValues(alpha: 0.16)
                    : AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: composerExpanded
                      ? scheme.primary
                      : AppTheme.borderSubtle,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    composerExpanded ? AppIcons.close : AppIcons.edit,
                    size: 14,
                    color: accent,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    composerExpanded ? context.l10n.close : context.l10n.status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: accent,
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
