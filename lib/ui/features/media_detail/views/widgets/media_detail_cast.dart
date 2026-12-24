import 'package:anix/domain/models/media_credits.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_character_cell.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_section_header.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_staff_card.dart';
import 'package:anix/ui/features/media_detail/views/widgets/open_person.dart';
import 'package:flutter/material.dart';

/// Who is in the title, with their voices, and who made it.
class MediaDetailCast extends StatelessWidget {
  const MediaDetailCast({super.key, required this.viewModel});

  final MediaDetailViewModel viewModel;

  /// Two rows of each; the whole lists have a page of their own.
  static const int _supportingShown = 6;
  static const int _staffShown = 6;

  Widget _roleTitle(String text) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 10),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: AppTheme.textSecondary,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = viewModel.media;
    final main = media.characters.where((c) => c.isMain).toList();
    final others = media.characters.where((c) => !c.isMain).toList();
    final staff = media.staff;
    if (media.characters.isEmpty && staff.isEmpty) {
      return ErrorEmptyState(
        pose: SuriPose.searchNoResults,
        title: l10n.castEmptyTitle,
        message: l10n.castEmptyMessage,
      );
    }
    final language = viewModel.voiceLanguage;
    void openAll() =>
        AppRoutes.mediaCharacters(context, media, voiceLanguage: language);

    Widget grid(Iterable<MediaCharacter> characters) => _Rows(
      columns: 3,
      rowGap: 20,
      children: [
        for (final character in characters)
          if (character.voiceIn(language) case final voice)
            MediaCharacterCell(
              character: character,
              voice: voice,
              onTap: () => openCharacter(context, character, media.id),
              onTapVoice: voice == null
                  ? null
                  : () => openVoice(context, voice, media.id),
            ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: mediaDetailInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (media.characters.isNotEmpty)
            // The whole list is where the voices change language.
            MediaDetailSectionHeader(
              title: l10n.characters,
              isFirst: true,
              onOpen:
                  media.hasMoreCharacters ||
                      others.length > _supportingShown ||
                      viewModel.voiceLanguages.length > 1
                  ? openAll
                  : null,
            ),
          if (main.isNotEmpty) ...[_roleTitle(l10n.roleMain), grid(main)],
          if (others.isNotEmpty) ...[
            if (main.isNotEmpty) const SizedBox(height: 18),
            _roleTitle(l10n.roleSupporting),
            grid(others.take(_supportingShown)),
          ],
          if (staff.isNotEmpty) ...[
            MediaDetailSectionHeader(
              title: l10n.staff,
              isFirst: media.characters.isEmpty,
              onOpen: media.hasMoreStaff || staff.length > _staffShown
                  ? () => AppRoutes.mediaStaff(context, media)
                  : null,
            ),
            _Rows(
              columns: 2,
              rowGap: 10,
              children: [
                for (final person in staff.take(_staffShown))
                  MediaStaffCard(
                    person: person,
                    onTap: () => openStaffMember(context, person, media.id),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// [children] in rows of [columns] of the same width, each row as tall as
/// its tallest.
class _Rows extends StatelessWidget {
  const _Rows({
    required this.columns,
    required this.rowGap,
    required this.children,
  });

  final int columns;
  final double rowGap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    spacing: rowGap,
    children: [
      for (var start = 0; start < children.length; start += columns)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              for (var i = start; i < start + columns; i++)
                Expanded(
                  child: i < children.length
                      ? children[i]
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ],
  );
}
