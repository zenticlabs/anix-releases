import 'package:anix/domain/models/feed_activity_deck_group.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/collapsible_box.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/reviews/views/widgets/post_text.dart';
import 'package:flutter/material.dart';

/// One row of a profile's Activity tab. Consecutive updates of the same title
/// arrive as one [group] ("Watched ep. 39 – 42 of Gintama"); list updates sit
/// on the page between hairlines, text posts in a flat block.
class ProfileCompactActivityTile extends StatelessWidget {
  const ProfileCompactActivityTile({
    super.key,
    required this.group,
    required this.relativeTime,
    required this.onTapCard,
    required this.onToggleLike,
    required this.onTapComment,
    this.onTapMedia,
    this.onLongPress,
    this.isSelected = false,
    this.selectionMode = false,
    this.canSelect = false,
  });

  final FeedActivityDeckGroup group;
  final String relativeTime;
  final VoidCallback onTapCard;
  final VoidCallback onToggleLike;
  final VoidCallback onTapComment;
  final ValueChanged<Media>? onTapMedia;
  final VoidCallback? onLongPress;
  final bool isSelected;
  final bool selectionMode;
  final bool canSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final item = group.latest;
    final media = item.media;
    final isList = item.kind == FeedActivityKind.list && media != null;
    final selectedTint = scheme.primary.withValues(alpha: 0.12);

    final actions = Row(
      children: [
        if (selectionMode && canSelect)
          Icon(
            isSelected ? AppIcons.checkCircle : AppIcons.radioOff,
            size: 18,
            color: isSelected ? scheme.primary : AppTheme.textMuted,
          ),
        if (!isList) const Spacer(),
        _CompactActionChip(
          icon: AppIcons.comment,
          count: group.totalReplies,
          color: AppTheme.textSecondary,
          onTap: selectionMode
              ? (canSelect ? (onLongPress ?? () {}) : () {})
              : onTapComment,
        ),
        _CompactActionChip(
          icon: item.isLiked ? AppIcons.heart : AppIcons.heartOutline,
          count: group.totalLikes,
          color: item.isLiked ? scheme.error : AppTheme.textSecondary,
          onTap: selectionMode
              ? (canSelect ? (onLongPress ?? () {}) : () {})
              : onToggleLike,
        ),
      ],
    );

    final meta = group.isDeck
        ? '$relativeTime · ${context.l10n.activityUpdatesCount(group.count)}'
        : relativeTime;

    if (!isList) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Material(
          color: isSelected
              ? Color.alphaBlend(selectedTint, AppTheme.surfaceElevated)
              : AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: selectionMode ? (canSelect ? onLongPress : null) : onTapCard,
            onLongPress: canSelect ? onLongPress : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 6, 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meta,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: IgnorePointer(
                      ignoring: selectionMode,
                      child: CollapsibleBox(
                        maxHeight: 240,
                        child: PostText(html: item.text),
                      ),
                    ),
                  ),
                  actions,
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: isSelected ? selectedTint : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: selectionMode ? (canSelect ? onLongPress : null) : onTapCard,
        onLongPress: canSelect ? onLongPress : null,
        child: Container(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppTheme.surfaceElevated)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: !selectionMode && onTapMedia != null
                    ? () => onTapMedia!(media)
                    : null,
                child: MediaCover(
                  imageUrl: media.bestCover,
                  coverColorHex: media.coverColorHex,
                  width: 48,
                  height: 68,
                  borderRadius: 8,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.35,
                          color: AppTheme.textSecondary,
                        ),
                        children: [
                          TextSpan(text: group.summaryPrefix(context.l10n)),
                          TextSpan(
                            text: media.title.userPreferred,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      meta,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                    Transform.translate(
                      offset: const Offset(-8, 0),
                      child: actions,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactActionChip extends StatelessWidget {
  const _CompactActionChip({
    required this.icon,
    required this.count,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final int count;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        alignment: Alignment.center,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15.5, color: color),
              const SizedBox(width: 4),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: color,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
