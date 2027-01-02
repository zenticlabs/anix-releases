import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/tab_card.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_reply_count.dart';
import 'package:flutter/material.dart';

/// A thread of the whole forum: how its post begins, the cover of the title
/// it is about, when there is one, and who answered last.
class ForumConversationCard extends StatelessWidget {
  const ForumConversationCard({
    super.key,
    required this.thread,
    this.listed,
    required this.onTap,
  });

  final ForumThread thread;

  /// The category the whole list is of: its cards don't repeat it.
  final ForumCategory? listed;
  final VoidCallback onTap;

  static const Size _coverSize = Size(44, 62);

  /// Between one card and the next, and inside each.
  static const double gap = 12;
  static const EdgeInsets padding = EdgeInsets.fromLTRB(14, 13, 14, 12);

  @override
  Widget build(BuildContext context) {
    final category = thread.category;
    final media = thread.media;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: TabCard.decoration,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (category != null && category != listed) ...[
                  _category(context, category),
                  const SizedBox(height: 6),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _words()),
                    if (media != null) ...[
                      const SizedBox(width: 12),
                      MediaCover(
                        imageUrl: media.coverLarge,
                        coverColorHex: media.coverColorHex,
                        width: _coverSize.width,
                        height: _coverSize.height,
                        borderRadius: 8,
                        hero: false,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 11),
                _foot(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _category(BuildContext context, ForumCategory category) => Row(
    children: [
      Icon(
        forumCategoryIcon(category),
        size: 15,
        color: AppTheme.textSecondary,
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          category.label(context.l10n),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      ),
    ],
  );

  Widget _words() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        thread.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 15,
          height: 1.35,
          fontWeight: FontWeight.w700,
          color: AppTheme.textPrimary,
        ),
      ),
      if (thread.excerpt.isNotEmpty) ...[
        const SizedBox(height: 5),
        Text(
          thread.excerpt,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13.5,
            height: 1.5,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    ],
  );

  Widget _foot(BuildContext context) {
    final hasReplies = thread.replyCount > 0;
    final person = hasReplies ? thread.lastReplier ?? thread.user : thread.user;
    final date = forumDate(
      context.l10n,
      hasReplies ? thread.repliedAt : thread.createdAt,
    );
    return Row(
      children: [
        MediaCover.avatar(imageUrl: person.avatarUrl, size: 22),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            [person.name, date].where((text) => text.isNotEmpty).join(', '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
        ),
        const SizedBox(width: 12),
        ForumReplyCount(thread.replyCount),
      ],
    );
  }
}
