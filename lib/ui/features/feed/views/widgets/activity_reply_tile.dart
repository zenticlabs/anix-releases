import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/collapsible_box.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_action.dart';
import 'package:anix/ui/features/reviews/views/widgets/post_text.dart';
import 'package:flutter/material.dart';

/// One comment of an opened activity, flat on the sheet (hairlines between).
class ActivityReplyTile extends StatelessWidget {
  const ActivityReplyTile({
    super.key,
    required this.reply,
    required this.relativeTime,
    required this.isOwn,
    required this.isDeleting,
    required this.onTapUser,
    required this.onToggleLike,
    required this.onDelete,
  });

  final ActivityReplyItem reply;
  final String relativeTime;
  final bool isOwn;
  final bool isDeleting;
  final VoidCallback? onTapUser;
  final VoidCallback? onToggleLike;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 12),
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
                          imageUrl: reply.user.avatarUrl,
                          width: 28,
                          height: 28,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          reply.user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        relativeTime,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isOwn)
                IconButton(
                  onPressed: isDeleting ? null : onDelete,
                  tooltip: context.l10n.deleteComment,
                  visualDensity: VisualDensity.compact,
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
              FeedAction(
                icon: reply.isLiked ? AppIcons.heart : AppIcons.heartOutline,
                count: reply.likeCount,
                color: reply.isLiked ? scheme.error : AppTheme.textSecondary,
                onTap: onToggleLike,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CollapsibleBox(
              maxHeight: 420,
              child: PostText(html: reply.text),
            ),
          ),
        ],
      ),
    );
  }
}
