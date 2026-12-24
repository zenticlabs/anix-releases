import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_reply_count.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:flutter/material.dart';

/// The discussions of a title's episodes or chapters, side by side: the
/// number says which.
class EpisodeThreadsRow extends StatelessWidget {
  const EpisodeThreadsRow({
    super.key,
    required this.threads,
    required this.isAnime,
    required this.onOpen,
  });

  /// Each about a part of the title ([ForumThread.part]).
  final List<ForumThread> threads;
  final bool isAnime;
  final ValueChanged<ForumThread> onOpen;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: mediaDetailInset),
    child: Row(
      spacing: 8,
      children: [for (final thread in threads) _card(context, thread)],
    ),
  );

  Widget _card(BuildContext context, ForumThread thread) {
    final l10n = context.l10n;
    final part = thread.part;
    final last = part?.to;
    final count = last == null ? 1 : 2;
    return Container(
      clipBehavior: Clip.antiAlias,
      constraints: const BoxConstraints(minWidth: 86),
      decoration: AppTheme.coverCardDecoration(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => onOpen(thread),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAnime
                        ? l10n.threadEpisode(count)
                        : l10n.threadChapter(count),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    last == null ? '${part?.from}' : '${part?.from}–$last',
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                  const SizedBox(height: 5),
                  ForumReplyCount(thread.replyCount),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
