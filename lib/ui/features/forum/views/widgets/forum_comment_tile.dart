import 'package:anix/domain/utils/forum_comment_rows.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/collapsible_box.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_answer_lines.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_post_actions.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_block_view.dart';
import 'package:flutter/material.dart';

/// One comment of a thread. A line falls from its author's picture and curves
/// into the pictures of those who answered, one step to the right.
class ForumCommentTile extends StatelessWidget {
  const ForumCommentTile({
    super.key,
    required this.row,
    required this.revealed,
    required this.onReveal,
    required this.onOpenUrl,
    this.onOpenUser,
    this.onOpenImage,
    this.onLike,
    this.onReply,
    this.onMore,
    this.picture,
    this.state,
  });

  final ForumCommentRow row;

  /// The spoilers of this comment already shown.
  final Set<int> revealed;
  final ValueChanged<int> onReveal;
  final ValueChanged<String> onOpenUrl;

  /// Null when the names lead nowhere.
  final ValueChanged<String>? onOpenUser;
  final ValueChanged<String>? onOpenImage;

  /// Null for one others don't see.
  final VoidCallback? onLike;

  /// See [ForumPostActions].
  final VoidCallback? onReply;

  /// Opens what else can be done with it: copy, report or delete.
  final VoidCallback? onMore;

  /// In place of the author's.
  final Widget? picture;

  /// Before what can be done with it.
  final Widget? state;

  static const double avatarSize = ForumAnswerLines.avatarSize;
  static const double _headerHeight = ForumAnswerLines.headerHeight;
  static const double _step = ForumAnswerLines.step;

  @override
  Widget build(BuildContext context) {
    final comment = row.comment;
    return CustomPaint(
      painter: ForumAnswerLines(
        depth: row.depth,
        openLines: row.openLines,
        hasAnswers: row.hasAnswers,
      ),
      child: Padding(
        padding: EdgeInsets.only(left: row.depth * _step),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _header(context)),
                if (onMore case final onMore?)
                  ForumMoreButton(onPressed: onMore),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: _step),
              child: CollapsibleBox(
                maxHeight: 560,
                child: Column(
                  children: [
                    for (final (index, block) in comment.blocks.indexed)
                      ReviewBlockView(
                        block: block,
                        isFirst: index == 0,
                        isLast: index == comment.blocks.length - 1,
                        fontSize: 14.5,
                        revealed: revealed,
                        onReveal: onReveal,
                        onOpenUrl: onOpenUrl,
                        onOpenImage: onOpenImage,
                      ),
                  ],
                ),
              ),
            ),
            if (state case final state?)
              Padding(
                padding: const EdgeInsets.only(left: _step, top: 8),
                child: state,
              ),
            // The heart's own padding hangs left of the text's edge.
            Padding(
              padding: const EdgeInsets.only(left: _step - 8),
              child: ForumPostActions(
                isLiked: comment.isLiked,
                likeCount: comment.likeCount,
                onLike: onLike,
                onReply: onReply,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final comment = row.comment;
    final name = comment.user.name;
    final answered = row.answered;
    // Goes to the next line whole.
    final date = forumDate(
      context.l10n,
      comment.createdAt,
    ).replaceAll(' ', '\u00A0');
    return InkWell(
      onTap: name.isEmpty || onOpenUser == null
          ? null
          : () => onOpenUser!(name),
      borderRadius: BorderRadius.circular(10),
      child: Row(
        // The lines point at the picture, however tall the name gets.
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: _headerHeight,
            child: Center(
              child:
                  picture ??
                  MediaCover.avatar(
                    imageUrl: comment.user.avatarUrl,
                    size: avatarSize,
                  ),
            ),
          ),
          const SizedBox(width: _step - avatarSize),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: _headerHeight),
              alignment: Alignment.centerLeft,
              child: Text.rich(
                TextSpan(
                  text: name,
                  children: [
                    if (answered != null)
                      TextSpan(
                        text: ' › $answered',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    if (date.isNotEmpty)
                      TextSpan(
                        text: '  $date',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textMuted,
                        ),
                      ),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
