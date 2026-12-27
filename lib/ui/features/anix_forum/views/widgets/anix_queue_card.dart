import 'package:anix/domain/models/anix_queue_item.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/author_line.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_block_view.dart';
import 'package:flutter/material.dart';

/// What AniX is deciding now, whole, on a block as tall as its text.
class AniXQueueCard extends StatefulWidget {
  const AniXQueueCard({
    super.key,
    required this.item,
    required this.onOpenUrl,
    this.onOpen,
  });

  final AniXQueueItem item;
  final ValueChanged<String> onOpenUrl;

  /// Opens the thread around it, when it has one to see.
  final VoidCallback? onOpen;

  @override
  State<AniXQueueCard> createState() => _AniXQueueCardState();
}

class _AniXQueueCardState extends State<AniXQueueCard> {
  final Set<int> _revealed = {};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = widget.item;
    final isReply = item.postId != null;
    return SolidBlock(
      padding: EdgeInsets.zero,
      radius: 18,
      child: InkWell(
        onTap: widget.onOpen,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthorLine(
                user: item.author,
                date: [
                  if (!item.kind.isReport) item.kindLabel(l10n),
                  forumDate(l10n, item.since),
                ].where((text) => text.isNotEmpty).join(', '),
              ),
              const SizedBox(height: 14),
              // Every reason, however many: the line above cuts them.
              if (item.kind.isReport)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    item.kindLabel(l10n),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.softRed,
                    ),
                  ),
                ),
              Text(
                isReply ? l10n.aniXQueueIn(item.title) : item.title,
                style: isReply
                    ? const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AppTheme.textSecondary,
                      )
                    : AppTheme.sectionTitleStyle.copyWith(height: 1.3),
              ),
              const SizedBox(height: 8),
              for (final (index, block) in item.blocks.indexed)
                ReviewBlockView(
                  block: block,
                  isFirst: index == 0,
                  isLast: index == item.blocks.length - 1,
                  fontSize: 15,
                  revealed: _revealed,
                  onReveal: (spoiler) => setState(() => _revealed.add(spoiler)),
                  onOpenUrl: widget.onOpenUrl,
                ),
              if (item.notes.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    item.notes,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
