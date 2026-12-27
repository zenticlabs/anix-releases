import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:flutter/material.dart';

/// A thread of the whole forum, light, with who answered it last.
class ForumRecentRow extends StatelessWidget {
  const ForumRecentRow({super.key, required this.thread, required this.onTap});

  final ForumThread thread;
  final VoidCallback onTap;

  static const double _avatarSize = 38;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasReplies = thread.replyCount > 0;
    final person = hasReplies ? thread.lastReplier ?? thread.user : thread.user;
    final date = forumDate(
      l10n,
      hasReplies ? thread.repliedAt : thread.createdAt,
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipOval(
              child: MediaCover(
                imageUrl: person.avatarUrl,
                width: _avatarSize,
                height: _avatarSize,
                hero: false,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    thread.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      [person.name, date].where((t) => t.isNotEmpty).join(' '),
                      l10n.forumReplies(thread.replyCount),
                    ].where((t) => t.isNotEmpty).join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
