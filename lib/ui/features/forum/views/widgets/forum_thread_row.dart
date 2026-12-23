import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:flutter/material.dart';

/// A discussion in a list, flat on the page. Its text stays out: it may
/// spoil. A tap opens it.
class ForumThreadRow extends StatelessWidget {
  const ForumThreadRow({super.key, required this.thread, required this.onTap});

  final ForumThread thread;
  final VoidCallback onTap;

  static const TextStyle _detailStyle = TextStyle(
    fontSize: 12,
    color: AppTheme.textMuted,
    fontFeatures: AppTheme.tabularFigures,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasReplies = thread.replyCount > 0;
    final date = hasReplies
        ? l10n.threadLastReply(forumDate(l10n, thread.repliedAt))
        : forumDate(l10n, thread.createdAt);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              thread.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    [
                      if (thread.user.name.isNotEmpty) thread.user.name,
                      if (date.isNotEmpty) date,
                    ].join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _detailStyle,
                  ),
                ),
                if (hasReplies) ...[
                  const SizedBox(width: 12),
                  const Icon(
                    AppIcons.comment,
                    size: 14,
                    color: AppTheme.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${thread.replyCount}',
                    semanticsLabel: l10n.commentsCount(thread.replyCount),
                    style: _detailStyle,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
