import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/banner_card.dart';
import 'package:flutter/material.dart';

/// The busiest threads as banners that scroll sideways, under their title.
class ForumBusiestRow extends StatelessWidget {
  const ForumBusiestRow({
    super.key,
    required this.threads,
    required this.onOpen,
  });

  /// Each with a `media`.
  final List<ForumThread> threads;
  final ValueChanged<ForumThread> onOpen;

  static const double _height = 150;

  @override
  Widget build(BuildContext context) {
    final extraScale =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 2.0) - 1.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Text(
            context.l10n.forumBusiest,
            style: AppTheme.sectionTitleStyle,
          ),
        ),
        SizedBox(
          height: _height + extraScale * 56,
          child: threads.length == 1
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _card(context, threads.single, fills: true),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: threads.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) =>
                      _card(context, threads[index]),
                ),
        ),
      ],
    );
  }

  Widget _card(BuildContext context, ForumThread thread, {bool fills = false}) {
    final media = thread.media;
    if (media == null) return const SizedBox.shrink();
    return BannerCard(
      key: ValueKey(thread.id),
      media: media,
      title: thread.title,
      titleLines: 2,
      width: fills ? double.infinity : 286,
      hero: false,
      onTap: () => onOpen(thread),
      line: Text(
        context.l10n.forumReplies(thread.replyCount),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: BannerCard.lineStyle,
      ),
    );
  }
}
