import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_card.dart';
import 'package:flutter/material.dart';

/// A titled row of covers in Explore, running off the screen's edge.
class DiscoverPosterRow extends StatelessWidget {
  const DiscoverPosterRow({
    super.key,
    required this.title,
    required this.items,
    required this.onTapMedia,
    this.onSeeAll,
  });

  final String title;
  final List<Media> items;
  final ValueChanged<Media> onTapMedia;

  /// Opens every title of the row; null leaves "See all" out.
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 16, right: onSeeAll == null ? 16 : 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.sectionTitleStyle,
                ),
              ),
              if (onSeeAll case final onSeeAll?)
                TextButton(onPressed: onSeeAll, child: Text(l10n.seeAll)),
            ],
          ),
        ),
        SizedBox(height: onSeeAll == null ? 12 : 4),
        SizedBox(
          height: 244,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final media = items[index];
              return MediaPosterCard(
                media: media,
                width: 126,
                subtitle: media.posterLine(l10n, withYear: true),
                onTap: () => onTapMedia(media),
              );
            },
          ),
        ),
      ],
    );
  }
}
