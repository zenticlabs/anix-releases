import 'package:anix/domain/utils/forum_comment_rows.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/collapsible_box.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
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
    this.onReport,
    this.onDelete,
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
  final VoidCallback? onReport;
  final VoidCallback? onDelete;

  /// In place of the author's.
  final Widget? picture;

  /// Before what can be done with it.
  final Widget? state;

  static const double avatarSize = 28;
  static const double _headerHeight = 44;

  /// From one picture to the next step's, which sits under the text.
  static const double _step = avatarSize + 10;

  @override
  Widget build(BuildContext context) {
    final comment = row.comment;
    return CustomPaint(
      painter: _AnswerLines(row),
      child: Padding(
        padding: EdgeInsets.only(left: row.depth * _step),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(context),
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
                onReport: onReport,
                onDelete: onDelete,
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
                  ClipOval(
                    child: MediaCover(
                      imageUrl: comment.user.avatarUrl,
                      width: avatarSize,
                      height: avatarSize,
                    ),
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

/// The lines that cross a row: those of the conversations still open on its
/// left, the curve into its picture and the one that starts under it.
class _AnswerLines extends CustomPainter {
  const _AnswerLines(this.row);

  final ForumCommentRow row;

  static const double _radius = 10;
  static const double _gap = 5;

  @override
  void paint(Canvas canvas, Size size) {
    const picture = ForumCommentTile.avatarSize / 2;
    const middle = ForumCommentTile._headerHeight / 2;
    final paint = Paint()
      ..color = AppTheme.borderSubtle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    double column(int step) => picture + step * ForumCommentTile._step;

    for (final (step, isOpen) in row.openLines.indexed) {
      if (!isOpen) continue;
      final x = column(step);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    if (row.depth > 0) {
      final x = column(row.depth - 1);
      canvas.drawPath(
        Path()
          ..moveTo(x, 0)
          ..lineTo(x, middle - _radius)
          ..quadraticBezierTo(x, middle, x + _radius, middle)
          ..lineTo(column(row.depth) - picture - _gap, middle),
        paint,
      );
    }
    if (row.hasAnswers) {
      final x = column(row.depth);
      canvas.drawLine(
        Offset(x, middle + picture + _gap),
        Offset(x, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_AnswerLines oldDelegate) => oldDelegate.row != row;
}
