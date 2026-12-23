import 'dart:math' as math;

import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/author_line.dart';
import 'package:anix/ui/core/widgets/collapsible_box.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_like_button.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_block_view.dart';
import 'package:flutter/material.dart';

/// One comment of a thread. Answers sit to the right of what they answer,
/// along a line.
class ForumCommentTile extends StatelessWidget {
  const ForumCommentTile({
    super.key,
    required this.comment,
    required this.depth,
    required this.revealed,
    required this.onReveal,
    required this.onOpenUrl,
    required this.onOpenUser,
    required this.onOpenImage,
    required this.onLike,
  });

  final ForumComment comment;

  /// 0 for a comment of the thread itself.
  final int depth;

  /// The spoilers of this comment already shown.
  final Set<int> revealed;
  final ValueChanged<int> onReveal;
  final ValueChanged<String> onOpenUrl;
  final ValueChanged<String> onOpenUser;
  final ValueChanged<String> onOpenImage;
  final VoidCallback onLike;

  /// Deeper answers stay here, or their text would have no width left.
  static const int _maxIndent = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = comment.user.name;
    Widget tile = Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthorLine(
            user: comment.user,
            date: forumDate(l10n, comment.createdAt),
            avatarSize: 28,
            onTap: name.isEmpty ? null : () => onOpenUser(name),
            trailing: ForumLikeButton(
              isLiked: comment.isLiked,
              count: comment.likeCount,
              onTap: onLike,
            ),
          ),
          CollapsibleBox(
            maxHeight: 560,
            child: Column(
              children: [
                for (final block in comment.blocks)
                  ReviewBlockView(
                    block: block,
                    fontSize: 14.5,
                    revealed: revealed,
                    onReveal: onReveal,
                    onOpenUrl: onOpenUrl,
                    onOpenImage: onOpenImage,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    for (var i = 0; i < math.min(depth, _maxIndent); i++) {
      tile = DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: AppTheme.borderSubtle)),
        ),
        child: Padding(padding: const EdgeInsets.only(left: 14), child: tile),
      );
    }
    return tile;
  }
}
