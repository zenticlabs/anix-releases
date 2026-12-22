import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/media_card.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:flutter/material.dart';

/// Characters & voices, staff, relations and recommendations of a media.
class MediaDetailRelatedContent extends StatelessWidget {
  const MediaDetailRelatedContent({
    super.key,
    required this.media,
    required this.onOpenMedia,
  });

  final Media media;
  final ValueChanged<Media> onOpenMedia;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (media.characters.isNotEmpty) ...[
          const SizedBox(height: 24),
          MediaDetailSectionTitle(context.l10n.detailCharacters),
          const SizedBox(height: 12),
          SizedBox(
            height: 166,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: media.characters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) =>
                  MediaCharacterCard(character: media.characters[index]),
            ),
          ),
        ],
        if (media.staff.isNotEmpty) ...[
          const SizedBox(height: 24),
          MediaDetailSectionTitle(context.l10n.staff),
          const SizedBox(height: 10),
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: media.staff.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) =>
                  MediaStaffCard(staff: media.staff[index]),
            ),
          ),
        ],
        if (media.relations.isNotEmpty) ...[
          const SizedBox(height: 24),
          MediaDetailSectionTitle(context.l10n.detailRelations),
          const SizedBox(height: 12),
          SizedBox(
            height: 236,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: media.relations.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final rel = media.relations[index];
                return MediaPosterCard(
                  media: rel.media,
                  width: 120,
                  fact: rel.relationLabel(context.l10n),
                  subtitle: rel.media.posterLine(context.l10n),
                  onTap: () => onOpenMedia(rel.media),
                );
              },
            ),
          ),
        ],
        if (media.recommendations.isNotEmpty) ...[
          const SizedBox(height: 24),
          MediaDetailSectionTitle(context.l10n.detailRecommendations),
          const SizedBox(height: 12),
          SizedBox(
            height: 236,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: media.recommendations.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final rec = media.recommendations[index];
                return MediaPosterCard(
                  media: rec,
                  width: 120,
                  subtitle: rec.posterLine(context.l10n),
                  onTap: () => onOpenMedia(rec),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
