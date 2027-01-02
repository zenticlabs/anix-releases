import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_episode_card.dart';
import 'package:flutter/material.dart';

/// The discussions of the week's episodes as covers that scroll sideways,
/// under their title.
class ForumEpisodesRow extends StatelessWidget {
  const ForumEpisodesRow({
    super.key,
    required this.threads,
    required this.onOpen,
    required this.onSeeAll,
  });

  final List<ForumThread> threads;
  final ValueChanged<ForumThread> onOpen;
  final VoidCallback onSeeAll;

  static const double cardWidth = 128;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 4, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.forumEpisodes,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.sectionTitleStyle,
                ),
              ),
              TextButton(onPressed: onSeeAll, child: Text(l10n.seeAll)),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              for (final thread in threads)
                ForumEpisodeCard(
                  key: ValueKey('episode_${thread.id}'),
                  thread: thread,
                  width: cardWidth,
                  onTap: () => onOpen(thread),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
