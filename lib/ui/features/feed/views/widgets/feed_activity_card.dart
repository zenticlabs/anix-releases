import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/tab_card.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/collapsible_box.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_action.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_activity_user_header.dart';
import 'package:anix/ui/features/reviews/views/widgets/post_text.dart';
import 'package:flutter/material.dart';

class FeedActivityCard extends StatelessWidget {
  const FeedActivityCard({
    super.key,
    required this.item,
    required this.relativeTime,
    this.onTapUser,
    required this.onTapMedia,
    required this.onToggleLike,
    this.onToggleSubscribe,
    this.onTapCard,
    this.onLongPress,
    this.isSelected = false,
    this.selectionMode = false,
    this.canSelect = false,
  });

  final FeedActivityItem item;
  final String relativeTime;
  final VoidCallback? onTapUser;
  final ValueChanged<Media> onTapMedia;
  final VoidCallback onToggleLike;
  final VoidCallback? onToggleSubscribe;
  final VoidCallback? onTapCard;
  final VoidCallback? onLongPress;
  final bool isSelected;
  final bool selectionMode;
  final bool canSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final media = item.media;
    final openReplies = selectionMode
        ? (canSelect ? onLongPress : null)
        : onTapCard;
    final cardColor = isSelected
        ? Color.alphaBlend(scheme.primary.withValues(alpha: 0.10), TabCard.fill)
        : TabCard.fill;
    final borderSide = isSelected
        ? BorderSide(color: scheme.primary, width: 1.5)
        : BorderSide.none;

    final isPicking = (selectionMode && canSelect) || isSelected;
    final Widget? trailingAction = isPicking
        ? Icon(
            isSelected ? AppIcons.checkCircle : AppIcons.radioOff,
            size: 18,
            color: isSelected ? scheme.primary : AppTheme.textMuted,
          )
        : (!selectionMode && onToggleSubscribe != null)
        ? Tooltip(
            message: item.isSubscribed
                ? context.l10n.muteActivity
                : context.l10n.followActivity,
            child: InkWell(
              onTap: onToggleSubscribe,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  item.isSubscribed ? AppIcons.bell : AppIcons.bellOffOutline,
                  size: 16.5,
                  color: item.isSubscribed
                      ? AppTheme.textSecondary.withValues(alpha: 0.78)
                      : AppTheme.textMuted.withValues(alpha: 0.45),
                ),
              ),
            ),
          )
        : null;

    // The time beside the name and the bell in the foot; picking takes the
    // time's place.
    final headTrailing = isPicking
        ? trailingAction
        : Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Text(
              relativeTime,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textMuted,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          );
    final footLeading = isPicking ? null : trailingAction;

    if (item.kind == FeedActivityKind.list && media != null) {
      final summaryRichText = Text.rich(
        TextSpan(
          style: const TextStyle(
            fontSize: 14,
            color: AppTheme.textSecondary,
            height: 1.38,
          ),
          children: [
            TextSpan(text: item.summaryPrefix(context.l10n)),
            TextSpan(
              text: media.title.userPreferred,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      );

      final picture = Stack(
        fit: StackFit.expand,
        children: [
          MediaCover(
            imageUrl: media.bestCover,
            coverColorHex: media.coverColorHex,
            borderRadius: 0,
          ),
          if (!selectionMode)
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: () => onTapMedia(media)),
              ),
            ),
        ],
      );

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(TabCard.radius),
            side: borderSide,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: openReplies,
            onLongPress: canSelect ? onLongPress : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 136),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TabCardCover(child: picture),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 4, 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  FeedActivityUserHeader(
                                    user: item.user,
                                    onTap: selectionMode ? null : onTapUser,
                                    trailing: headTrailing,
                                  ),
                                  const SizedBox(height: 8),
                                  summaryRichText,
                                ],
                              ),
                            ),
                            _ActivityFooterRow(
                              item: item,
                              leading: footLeading,
                              onTapComment: openReplies,
                              onToggleLike: selectionMode
                                  ? (canSelect ? (onLongPress ?? () {}) : () {})
                                  : onToggleLike,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TabCard.radius),
          side: borderSide,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: openReplies,
          onLongPress: canSelect ? onLongPress : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 4, 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FeedActivityUserHeader(
                        user: item.user,
                        onTap: selectionMode ? null : onTapUser,
                        trailing: headTrailing,
                      ),
                      const SizedBox(height: 2),
                      IgnorePointer(
                        ignoring: selectionMode,
                        child: CollapsibleBox(
                          maxHeight: 320,
                          child: PostText(html: item.text, fontSize: 14.5),
                        ),
                      ),
                    ],
                  ),
                ),
                _ActivityFooterRow(
                  item: item,
                  leading: footLeading,
                  onTapComment: openReplies,
                  onToggleLike: selectionMode
                      ? (canSelect ? (onLongPress ?? () {}) : () {})
                      : onToggleLike,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityFooterRow extends StatelessWidget {
  const _ActivityFooterRow({
    required this.item,
    this.leading,
    required this.onTapComment,
    required this.onToggleLike,
  });

  final FeedActivityItem item;
  final Widget? leading;
  final VoidCallback? onTapComment;
  final VoidCallback onToggleLike;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Align(alignment: Alignment.centerLeft, child: leading),
        ),
        FeedAction(
          icon: AppIcons.comment,
          count: item.replyCount,
          onTap: onTapComment,
        ),
        FeedAction(
          icon: item.isLiked ? AppIcons.heart : AppIcons.heartOutline,
          count: item.likeCount,
          color: item.isLiked ? scheme.error : AppTheme.textSecondary,
          onTap: onToggleLike,
        ),
      ],
    );
  }
}
