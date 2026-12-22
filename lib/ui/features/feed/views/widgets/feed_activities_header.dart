import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:flutter/material.dart';

/// "Activities" title with the pill that opens/closes the status composer,
/// over the "All" / "Friends" tabs when [onSelectFriendsOnly] is given.
class FeedActivitiesHeader extends StatelessWidget {
  const FeedActivitiesHeader({
    super.key,
    required this.composerExpanded,
    required this.onToggleComposer,
    this.friendsOnly = false,
    this.onSelectFriendsOnly,
  });

  final bool composerExpanded;
  final VoidCallback onToggleComposer;
  final bool friendsOnly;
  final ValueChanged<bool>? onSelectFriendsOnly;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = composerExpanded ? scheme.primary : AppTheme.textPrimary;
    final onSelect = onSelectFriendsOnly;
    final title = Padding(
      padding: EdgeInsets.fromLTRB(16, 22, 16, onSelect == null ? 12 : 4),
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
    if (onSelect == null) return title;
    return Column(
      children: [
        title,
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: UnderlineTabs(
            tabs: [
              UnderlineTab(context.l10n.feedTabAll),
              UnderlineTab(context.l10n.feedTabFriends),
            ],
            selectedIndex: friendsOnly ? 1 : 0,
            onSelect: (index) => onSelect(index == 1),
          ),
        ),
      ],
    );
  }
}
