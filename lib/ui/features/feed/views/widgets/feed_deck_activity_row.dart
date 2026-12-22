import 'package:anix/domain/models/feed_activity_deck_group.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_action.dart';
import 'package:flutter/material.dart';

/// One row of an opened deck: "Ep. 33 · 2h ago" with its own replies and like.
/// In a deck of several titles ([showMedia]) the row is a title, with its
/// cover and name. Tapping opens the (latest) activity; long-press selects.
class FeedDeckActivityRow extends StatelessWidget {
  const FeedDeckActivityRow({
    super.key,
    required this.group,
    required this.relativeTime,
    required this.onTap,
    required this.onTapComment,
    required this.onToggleLike,
    this.showMedia = false,
    this.onTapMedia,
    this.onLongPress,
    this.selectionMode = false,
    this.canSelect = false,
    this.isSelected = false,
  });

  /// A single activity, or the updates of one title.
  final FeedActivityDeckGroup group;
  final String relativeTime;
  final VoidCallback onTap;
  final VoidCallback onTapComment;
  final VoidCallback onToggleLike;
  final bool showMedia;
  final VoidCallback? onTapMedia;
  final VoidCallback? onLongPress;
  final bool selectionMode;
  final bool canSelect;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final item = group.latest;
    final media = showMedia ? item.media : null;
    final selecting = selectionMode && canSelect;
    final VoidCallback? tap = selectionMode
        ? (canSelect ? onLongPress : null)
        : onTap;

    return Material(
      color: isSelected
          ? scheme.primary.withValues(alpha: 0.10)
          : Colors.transparent,
      child: InkWell(
        onTap: tap,
        onLongPress: canSelect ? onLongPress : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 46),
          child: Padding(
            padding: media == null
                ? const EdgeInsets.fromLTRB(16, 2, 4, 2)
                : const EdgeInsets.fromLTRB(14, 5, 4, 5),
            child: Row(
              children: [
                if (media != null) ...[
                  GestureDetector(
                    onTap: selectionMode ? null : onTapMedia,
                    child: MediaCover(
                      imageUrl: media.bestCover,
                      coverColorHex: media.coverColorHex,
                      width: 36,
                      height: 50,
                      borderRadius: 6,
                    ),
                  ),
                  const SizedBox(width: 11),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (media != null)
                        Text(
                          media.title.userPreferred,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: group.deckRowLabel(context.l10n),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: media == null
                                    ? AppTheme.textPrimary
                                    : AppTheme.textSecondary,
                              ),
                            ),
                            TextSpan(
                              text: '  ·  $relativeTime',
                              style: const TextStyle(color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: media == null ? 13 : 12,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selecting || isSelected)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      isSelected ? AppIcons.checkCircle : AppIcons.radioOff,
                      size: 18,
                      color: isSelected ? scheme.primary : AppTheme.textMuted,
                    ),
                  )
                else ...[
                  FeedAction(
                    icon: AppIcons.comment,
                    count: group.totalReplies,
                    onTap: onTapComment,
                  ),
                  FeedAction(
                    icon: item.isLiked ? AppIcons.heart : AppIcons.heartOutline,
                    count: group.totalLikes,
                    color: item.isLiked ? scheme.error : AppTheme.textSecondary,
                    onTap: onToggleLike,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
