import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_action.dart';
import 'package:flutter/material.dart';

class ActivityContextHeader extends StatelessWidget {
  const ActivityContextHeader({
    super.key,
    required this.activity,
    required this.relativeTime,
    required this.onTapUser,
    required this.onTapMedia,
    required this.onToggleLike,
    this.onToggleSubscribe,
    this.onDelete,
    this.isDeleting = false,
  });

  final FeedActivityItem activity;
  final String relativeTime;
  final VoidCallback? onTapUser;
  final VoidCallback? onTapMedia;
  final VoidCallback? onToggleLike;

  /// Turns this activity's notifications on or off; no bell without it.
  final VoidCallback? onToggleSubscribe;
  final VoidCallback? onDelete;
  final bool isDeleting;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final media = activity.media;
    final replyLabel = activity.replyCount == 1
        ? context.l10n.oneComment
        : context.l10n.commentsCount(activity.replyCount);

    return SolidBlock(
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onTapUser,
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipOval(
                        child: MediaCover(
                          imageUrl: activity.user.avatarUrl,
                          width: 28,
                          height: 28,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          activity.user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '• $relativeTime',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (onToggleSubscribe != null)
                IconButton(
                  onPressed: onToggleSubscribe,
                  tooltip: activity.isSubscribed
                      ? context.l10n.muteActivity
                      : context.l10n.followActivity,
                  icon: Icon(
                    activity.isSubscribed
                        ? AppIcons.bell
                        : AppIcons.bellOffOutline,
                    size: 18,
                    color: activity.isSubscribed
                        ? scheme.primary
                        : AppTheme.textSecondary,
                  ),
                ),
              FeedAction(
                icon: activity.isLiked ? AppIcons.heart : AppIcons.heartOutline,
                count: activity.likeCount,
                color: activity.isLiked ? scheme.error : AppTheme.textSecondary,
                onTap: onToggleLike,
              ),
              if (onDelete != null)
                IconButton(
                  onPressed: isDeleting ? null : onDelete,
                  tooltip: context.l10n.deleteActivity,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  icon: isDeleting
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(
                          AppIcons.delete,
                          size: 18,
                          color: AppTheme.textMuted,
                        ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (activity.kind == FeedActivityKind.list && media != null)
            Row(
              children: [
                InkWell(
                  onTap: onTapMedia,
                  borderRadius: BorderRadius.circular(8),
                  child: MediaCover(
                    imageUrl: media.bestCover,
                    coverColorHex: media.coverColorHex,
                    width: 38,
                    height: 54,
                    borderRadius: 8,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.textSecondary,
                        height: 1.35,
                      ),
                      children: [
                        TextSpan(text: activity.summaryPrefix(context.l10n)),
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
                  ),
                ),
                const SizedBox(width: 10),
              ],
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 120),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(right: 10),
                child: Text(
                  activity.cleanText,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppTheme.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          if (activity.replyCount > 0) ...[
            const SizedBox(height: 10),
            Text(
              replyLabel,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMuted,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
