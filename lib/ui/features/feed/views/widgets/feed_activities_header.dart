import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// The "Activities" title, over a field that opens the status composer; while
/// it is open, a button beside the title closes it.
class FeedActivitiesHeader extends StatelessWidget {
  const FeedActivitiesHeader({
    super.key,
    required this.composerExpanded,
    required this.onToggleComposer,
    required this.viewerAvatarUrl,
  });

  final bool composerExpanded;
  final VoidCallback onToggleComposer;
  final String? viewerAvatarUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 12, 8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.activities,
                    style: AppTheme.sectionTitleStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (composerExpanded)
                  IconButton(
                    onPressed: onToggleComposer,
                    tooltip: l10n.close,
                    iconSize: 20,
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.surfaceCard,
                      foregroundColor: AppTheme.textPrimary,
                      fixedSize: const Size.square(40),
                      minimumSize: const Size.square(40),
                      padding: EdgeInsets.zero,
                      shape: const CircleBorder(),
                    ),
                    icon: const Icon(AppIcons.close),
                  ),
              ],
            ),
          ),
        ),
        if (!composerExpanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Material(
              color: AppTheme.surfaceElevated,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onToggleComposer,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
                    child: Row(
                      children: [
                        MediaCover.avatar(imageUrl: viewerAvatarUrl, size: 32),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            l10n.statusHint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ),
                        const Icon(
                          AppIcons.edit,
                          size: 18,
                          color: AppTheme.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
