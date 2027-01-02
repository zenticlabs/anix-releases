import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/utils/forum_comment_rows.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/face_fan.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/widgets/staggered_entrance.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_answer_lines.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// A comment of a thread with the answers to it: of a long conversation only
/// the first ones, until the person asks for the rest.
class ForumConversationView extends StatelessWidget {
  const ForumConversationView({
    super.key,
    required this.comment,
    required this.openedAt,
    this.folds = true,
    required this.onToggle,
    required this.tile,
  });

  final ForumComment comment;

  /// When the person asked for all of it; null while it is folded.
  final DateTime? openedAt;

  /// Off for one that always shows whole.
  final bool folds;
  final VoidCallback onToggle;
  final Widget Function(ForumCommentRow row) tile;

  /// Between one conversation and the next: space alone tells them apart.
  static const double gap = 28;

  @override
  Widget build(BuildContext context) {
    final openedAt = this.openedAt;
    final conversation = folds
        ? ForumConversation.of(comment, isOpen: openedAt != null)
        : ForumConversation.whole(comment);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, row) in conversation.rows.indexed)
          if (openedAt != null && index > ForumConversation.inSight)
            StaggeredEntrance(
              key: ValueKey(row.comment.id),
              index: index - ForumConversation.inSight - 1,
              startedAt: openedAt,
              child: tile(row),
            )
          else
            KeyedSubtree(key: ValueKey(row.comment.id), child: tile(row)),
        if (conversation.isFoldable)
          _FoldRow(
            hidden: conversation.hidden,
            onTap: openedAt == null ? onToggle : () => _fold(context),
          ),
      ],
    );
  }

  /// Goes back to the comment first: what is on screen is about to leave.
  Future<void> _fold(BuildContext context) async {
    final box = context.findRenderObject();
    if (box == null) return;
    final start = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0);
    if (start.offset < Scrollable.of(context).position.pixels) {
      await Scrollable.ensureVisible(
        context,
        duration: AppMotion.of(context, AppMotion.picture),
        curve: Curves.easeOutCubic,
      );
    }
    if (context.mounted) onToggle();
  }
}

/// Ends a long conversation: who else is in it and how many answers are left,
/// or, with nothing [hidden], the way to fold it again.
class _FoldRow extends StatelessWidget {
  const _FoldRow({required this.hidden, required this.onTap});

  final List<ForumComment> hidden;
  final VoidCallback onTap;

  static const double _faceSize = 26;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final people = {
      for (final comment in hidden) comment.user.id: comment.user,
    }.values.take(3).toList();
    return CustomPaint(
      painter: const ForumAnswerLines(depth: 1),
      child: Padding(
        padding: const EdgeInsets.only(left: ForumAnswerLines.step),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: ForumAnswerLines.headerHeight,
            ),
            child: Row(
              children: [
                if (people.isNotEmpty) ...[
                  FaceFan(
                    urls: [for (final user in people) user.avatarUrl],
                    size: const Size.square(_faceSize),
                    step: 17,
                  ),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    hidden.isEmpty
                        ? l10n.showLess
                        : l10n.forumMoreReplies(hidden.length),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
