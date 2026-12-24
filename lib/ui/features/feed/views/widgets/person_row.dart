import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// Someone on AniList: face, name, one [line] and what can be done with them.
class PersonRow extends StatelessWidget {
  const PersonRow({
    super.key,
    required this.user,
    required this.onTap,
    this.line,
    this.trailing,
    this.isPicked,
    this.isPinned = false,
  });

  final SocialUserSummary user;
  final VoidCallback onTap;
  final String? line;
  final Widget? trailing;

  /// While people are being picked, whether this one is; null otherwise.
  final bool? isPicked;

  /// Marked beside the name.
  final bool isPinned;

  @override
  Widget build(BuildContext context) {
    final line = this.line;
    final isPicked = this.isPicked;
    final accent = Theme.of(context).colorScheme.primary;
    return MergeSemantics(
      child: Semantics(
        checked: isPicked,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 7),
            child: Row(
              children: [
                if (isPicked != null) ...[
                  Icon(
                    isPicked ? AppIcons.checkCircle : AppIcons.radioOff,
                    size: 24,
                    color: isPicked ? accent : AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 12),
                ],
                MediaCover(
                  imageUrl: user.avatarUrl,
                  width: 44,
                  height: 44,
                  borderRadius: 22,
                  hero: false,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        spacing: 6,
                        children: [
                          Flexible(
                            child: Text(
                              user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          if (isPinned)
                            Icon(
                              AppIcons.pinned,
                              size: 13,
                              color: accent,
                              semanticLabel: context.l10n.friendsPinned,
                            ),
                        ],
                      ),
                      if (line != null)
                        Text(
                          line,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 10), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
