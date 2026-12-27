import 'package:anix/domain/models/anix_queue_item.dart';
import 'package:anix/domain/utils/review_text.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:flutter/material.dart';

/// One that waits after the one being decided; [onTap] brings it up.
class AniXQueueRow extends StatelessWidget {
  const AniXQueueRow({super.key, required this.item, required this.onTap});

  final AniXQueueItem item;
  final VoidCallback onTap;

  static const double _picture = 38;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = item.postId == null ? '' : plainReviewText(item.blocks);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              ClipOval(
                child: MediaCover(
                  imageUrl: item.author.avatarUrl,
                  width: _picture,
                  height: _picture,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text.isEmpty ? item.title : text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        item.kindLabel(l10n),
                        forumDate(l10n, item.since),
                      ].where((text) => text.isNotEmpty).join(', '),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
