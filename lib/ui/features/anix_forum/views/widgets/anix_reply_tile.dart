import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/domain/utils/forum_comment_rows.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_logo.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_state.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_comment_tile.dart';
import 'package:flutter/material.dart';

/// A reply in a public thread; its author sees one that isn't published too,
/// with where it stands.
class AniXReplyTile extends StatelessWidget {
  const AniXReplyTile({
    super.key,
    required this.row,
    required this.post,
    required this.revealed,
    required this.onReveal,
    required this.onOpenUrl,
    required this.onLike,
    this.onReply,
    this.onReport,
    this.onDelete,
  });

  /// Where [post] goes among the others.
  final ForumCommentRow row;
  final AniXPost post;

  /// The spoilers already shown.
  final Set<int> revealed;
  final ValueChanged<int> onReveal;
  final ValueChanged<String> onOpenUrl;
  final VoidCallback onLike;

  /// Null when the thread takes no more.
  final VoidCallback? onReply;
  final VoidCallback? onReport;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final isPublished = post.publication == AniXPublication.published;
    return ForumCommentTile(
      row: row,
      picture: post.isTeam
          ? const AniXLogo(size: ForumCommentTile.avatarSize)
          : null,
      state: isPublished ? null : _state(context),
      revealed: revealed,
      onReveal: onReveal,
      onOpenUrl: onOpenUrl,
      onLike: isPublished ? onLike : null,
      onReply: isPublished ? onReply : null,
      onReport: onReport,
      onDelete: onDelete,
    );
  }

  Widget _state(BuildContext context) {
    final l10n = context.l10n;
    if (post.publication == AniXPublication.waiting) {
      return AniXState(label: l10n.aniXWaiting, color: AniXState.waitingColor);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AniXState(label: l10n.aniXRefused, color: AppTheme.softRed),
        const SizedBox(height: 3),
        Text(
          post.refusalText(l10n),
          style: const TextStyle(
            fontSize: 13,
            height: 1.45,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
