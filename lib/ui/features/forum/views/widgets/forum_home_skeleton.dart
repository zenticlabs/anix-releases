import 'package:anix/ui/core/tabs/tab_card.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_conversation_card.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_episodes_row.dart';
import 'package:flutter/material.dart';

/// The covers of the week's episodes while they load, with their shape.
class ForumEpisodesSkeleton extends StatelessWidget {
  const ForumEpisodesSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const SkeletonScope(
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 180, height: 18, borderRadius: 6),
          SizedBox(height: 16),
          Row(spacing: 12, children: [_Cover(), _Cover(), _Cover(), _Cover()]),
        ],
      ),
    ),
  );
}

class _Cover extends StatelessWidget {
  const _Cover();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SkeletonBox(
        width: ForumEpisodesRow.cardWidth,
        height: 182,
        borderRadius: 14,
      ),
      SizedBox(height: 11),
      SkeletonBox(width: 110, height: 12, borderRadius: 5),
      SizedBox(height: 7),
      SkeletonBox(width: 70, height: 11, borderRadius: 5),
      SizedBox(height: 18),
    ],
  );
}

/// The cards while they load, with their shape.
class ForumCardsSkeleton extends StatelessWidget {
  const ForumCardsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SkeletonScope(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      child: Column(
        spacing: ForumConversationCard.gap,
        children: [
          // A screenful: a shorter page would move the tabs over it.
          for (var i = 0; i < 7; i++)
            Container(
              padding: ForumConversationCard.padding,
              decoration: TabCard.decoration,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 90, height: 11, borderRadius: 5),
                  SizedBox(height: 11),
                  SkeletonBox(height: 14, borderRadius: 5),
                  SizedBox(height: 12),
                  SkeletonBox(height: 11, borderRadius: 5),
                  SizedBox(height: 8),
                  SkeletonBox(width: 190, height: 11, borderRadius: 5),
                  SizedBox(height: 14),
                  Row(
                    children: [
                      SkeletonBox(width: 22, height: 22, borderRadius: 11),
                      SizedBox(width: 7),
                      SkeletonBox(width: 100, height: 11, borderRadius: 5),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
