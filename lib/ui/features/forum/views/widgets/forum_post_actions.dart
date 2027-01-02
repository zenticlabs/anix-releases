import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_like_button.dart';
import 'package:flutter/material.dart';

/// What the viewer does most with a comment: like it and answer it.
class ForumPostActions extends StatelessWidget {
  const ForumPostActions({
    super.key,
    required this.isLiked,
    required this.likeCount,
    this.onLike,
    this.onReply,
  });

  final bool isLiked;
  final int likeCount;

  /// Null when it can't be liked.
  final VoidCallback? onLike;

  /// Null when the thread is locked.
  final VoidCallback? onReply;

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
    ],
  );
}

/// Opens what else can be done with a post, beside its author's name: Google
/// Play wants reporting easy to find.
class ForumMoreButton extends StatelessWidget {
  const ForumMoreButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    icon: const Icon(AppIcons.more, size: 18),
    color: AppTheme.textMuted,
    // The dots end where the text under them does.
    alignment: Alignment.centerRight,
    padding: EdgeInsets.zero,
    style: IconButton.styleFrom(
      minimumSize: const Size.square(44),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    tooltip: context.l10n.moreOptions,
  );
}
