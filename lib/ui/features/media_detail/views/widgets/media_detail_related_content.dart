import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/media_card.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_side_row.dart';
import 'package:flutter/material.dart';

/// The titles near this one: its relations and what its fans recommend.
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
    final l10n = context.l10n;
    final relations = MediaRelation.sorted(media.relations, media.title);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (relations.isNotEmpty)
          MediaDetailSideRow(
            title: l10n.detailRelations,
            height: 236,
            itemCount: relations.length,
            itemBuilder: (context, index) {
              final relation = relations[index];
              return MediaPosterCard(
                media: relation.media,
                width: 120,
                fact: relation.relationLabel(context.l10n),
                subtitle: relation.media.posterLine(context.l10n),
                onTap: () => onOpenMedia(relation.media),
              );
            },
          ),
        if (media.recommendations.isNotEmpty)
          MediaDetailSideRow(
            title: l10n.detailRecommendations,
            height: 236,
            itemCount: media.recommendations.length,
            itemBuilder: (context, index) {
              final recommendation = media.recommendations[index];
              return MediaPosterCard(
                media: recommendation,
                width: 120,
                subtitle: recommendation.posterLine(context.l10n),
                onTap: () => onOpenMedia(recommendation),
              );
            },
          ),
      ],
    );
  }
}
