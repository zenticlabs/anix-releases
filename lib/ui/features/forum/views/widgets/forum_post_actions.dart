import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_like_button.dart';
import 'package:flutter/material.dart';

/// What the viewer can do with a comment: like it, answer it and, at the far
/// end, report it or delete their own.
class ForumPostActions extends StatelessWidget {
  const ForumPostActions({
    super.key,
    required this.isLiked,
    required this.likeCount,
    this.onLike,
    this.onReply,
    this.onReport,
    this.onDelete,
  });

  final bool isLiked;
  final int likeCount;

  /// Null when it can't be liked.
  final VoidCallback? onLike;

  /// Null when the thread is locked.
  final VoidCallback? onReply;

  /// Null for the viewer's own.
  final VoidCallback? onReport;

  /// Only for the viewer's own; null while it is being deleted too.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (onLike case final onLike?)
        ForumLikeButton(
          isLiked: isLiked,
          count: likeCount,
          onTap: onLike,
          alignment: MainAxisAlignment.start,
        ),
      Expanded(
        child: onReply == null
            ? const SizedBox.shrink()
            : Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: onReply,
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(
                    context.l10n.reply,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
      ),
      if (onReport case final onReport?) ForumReportButton(onPressed: onReport),
      if (onDelete case final onDelete?)
        ForumPostIconButton(
          icon: AppIcons.delete,
          tooltip: context.l10n.deleteComment,
          onPressed: onDelete,
        ),
    ],
  );
}

/// Reports a post on AniList's site.
class ForumReportButton extends StatelessWidget {
  const ForumReportButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ForumPostIconButton(
    icon: AppIcons.report,
    tooltip: context.l10n.report,
    onPressed: onPressed,
  );
}

/// A quiet icon among what can be done with a post.
class ForumPostIconButton extends StatelessWidget {
  const ForumPostIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    icon: Icon(icon, size: 17),
    color: AppTheme.textMuted,
    style: IconButton.styleFrom(
      minimumSize: const Size.square(44),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    tooltip: tooltip,
  );
}
