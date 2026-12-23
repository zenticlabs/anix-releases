import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/person_detail.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/people/view_models/staff_detail_view_model.dart';
import 'package:anix/ui/features/people/views/widgets/person_cover_row.dart';
import 'package:anix/ui/features/people/views/widgets/person_sheet.dart';
import 'package:flutter/material.dart';

/// Someone who makes titles: the characters they voice and what they worked
/// on, first what they are known for.
class StaffDetailSheet extends StatelessWidget {
  const StaffDetailSheet({
    super.key,
    required this.viewModel,
    required this.person,
    required this.onSelectMedia,
    required this.onSelectCharacter,
    required this.onOpenLink,
    required this.onOpenSite,
  });

  /// Owned by `AppRoutes.staff`, not disposed here.
  final StaffDetailViewModel viewModel;
  final UserStaffFavourite person;

  /// Called once the sheet has closed.
  final ValueChanged<Media> onSelectMedia;

  /// Opens over this sheet.
  final ValueChanged<UserCharacterFavourite> onSelectCharacter;
  final ValueChanged<String> onOpenLink;
  final ValueChanged<String> onOpenSite;

  @override
  Widget build(BuildContext context) => PersonSheet<StaffDetail>(
    viewModel: viewModel,
    name: person.name,
    imageUrl: person.imageUrl,
    siteUrl: person.siteUrl ?? 'https://anilist.co/staff/${person.id}',
    caption: (detail) => detail.occupations.join(', '),
    onOpenLink: onOpenLink,
    onOpenSite: onOpenSite,
    sections: (context, detail) {
      final roles = [
        if (detail.roles.isNotEmpty)
          PersonCoverRow(
            title: context.l10n.voiceRoles,
            items: [
              for (final role in detail.roles)
                (
                  imageUrl: role.character.imageUrl,
                  colorHex: null,
                  name: role.character.name,
                  note: role.media.title.userPreferred,
                  onTap: () => onSelectCharacter(role.character),
                ),
            ],
          ),
      ];
      final works = [
        if (detail.works.isNotEmpty)
          PersonCoverRow(
            title: context.l10n.mainWorks,
            items: [
              for (final work in detail.works)
                (
                  imageUrl: work.media.bestCover,
                  colorHex: work.media.coverColorHex,
                  name: work.media.title.userPreferred,
                  note: work.roles.join(', '),
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectMedia(work.media);
                  },
                ),
            ],
          ),
      ];
      return detail.isVoiceActor ? [...roles, ...works] : [...works, ...roles];
    },
  );
}
