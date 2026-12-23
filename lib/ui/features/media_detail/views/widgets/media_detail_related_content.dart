import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/media_card.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_side_row.dart';
import 'package:flutter/material.dart';

/// Characters & voices, staff, relations and recommendations of a media.
class MediaDetailRelatedContent extends StatelessWidget {
  const MediaDetailRelatedContent({
    super.key,
    required this.media,
    required this.onOpenMedia,
    required this.onOpenCharacter,
    required this.onOpenStaff,
  });

  final Media media;
  final ValueChanged<Media> onOpenMedia;
  final ValueChanged<UserCharacterFavourite> onOpenCharacter;
  final ValueChanged<UserStaffFavourite> onOpenStaff;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final relations = MediaRelation.sorted(media.relations, media.title);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (media.characters.isNotEmpty)
          MediaDetailSideRow(
            title: l10n.detailCharacters,
            height: 166,
            spacing: 10,
            itemCount: media.characters.length,
            itemBuilder: (context, index) {
              final character = media.characters[index];
              return MediaCharacterCard(
                character: character,
                onTap: () => onOpenCharacter(
                  UserCharacterFavourite(
                    id: character.id,
                    name: character.name,
                    imageUrl: character.imageUrl,
                  ),
                ),
              );
            },
          ),
        if (media.staff.isNotEmpty)
          MediaDetailSideRow(
            title: l10n.staff,
            height: 56,
            spacing: 20,
            itemCount: media.staff.length,
            itemBuilder: (context, index) {
              final person = media.staff[index];
              return MediaStaffCard(
                staff: person,
                onTap: () => onOpenStaff(
                  UserStaffFavourite(
                    id: person.id,
                    name: person.name,
                    imageUrl: person.imageUrl,
                  ),
                ),
              );
            },
          ),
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
