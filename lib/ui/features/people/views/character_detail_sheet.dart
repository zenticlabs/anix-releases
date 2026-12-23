import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/person_detail.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/people/view_models/character_detail_view_model.dart';
import 'package:anix/ui/features/people/views/widgets/person_cover_row.dart';
import 'package:anix/ui/features/people/views/widgets/person_sheet.dart';
import 'package:flutter/material.dart';

/// A character: who they are, who voices them and the titles they are in.
class CharacterDetailSheet extends StatelessWidget {
  const CharacterDetailSheet({
    super.key,
    required this.viewModel,
    required this.character,
    required this.isSharedFavourite,
    required this.onSelectMedia,
    required this.onSelectStaff,
    required this.onOpenLink,
    required this.onOpenSite,
  });

  /// Owned by `AppRoutes.character`, not disposed here.
  final CharacterDetailViewModel viewModel;
  final UserCharacterFavourite character;
  final bool isSharedFavourite;

  /// Called once the sheet has closed.
  final ValueChanged<Media> onSelectMedia;

  /// Opens over this sheet.
  final ValueChanged<UserStaffFavourite> onSelectStaff;
  final ValueChanged<String> onOpenLink;
  final ValueChanged<String> onOpenSite;

  @override
  Widget build(BuildContext context) => PersonSheet<CharacterDetail>(
    viewModel: viewModel,
    name: character.name,
    imageUrl: character.imageUrl,
    siteUrl:
        character.siteUrl ?? 'https://anilist.co/character/${character.id}',
    isSharedFavourite: isSharedFavourite,
    onOpenLink: onOpenLink,
    onOpenSite: onOpenSite,
    sections: (context, detail) => [
      if (detail.voiceActors.isNotEmpty)
        PersonCoverRow(
          title: context.l10n.voicedBy,
          coverWidth: 72,
          items: [
            for (final actor in detail.voiceActors)
              (
                imageUrl: actor.imageUrl,
                colorHex: null,
                name: actor.name,
                note: null,
                onTap: () => onSelectStaff(actor),
              ),
          ],
        ),
      if (detail.media.isNotEmpty)
        PersonCoverRow(
          title: context.l10n.mainWorks,
          items: [
            for (final media in detail.media)
              (
                imageUrl: media.bestCover,
                colorHex: media.coverColorHex,
                name: media.title.userPreferred,
                note: null,
                onTap: () {
                  Navigator.of(context).pop();
                  onSelectMedia(media);
                },
              ),
          ],
        ),
    ],
  );
}
