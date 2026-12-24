import 'package:anix/domain/models/media_standing.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/pill_rows.dart';
import 'package:anix/ui/features/discover/view_models/discover_browse_view_model.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_pill.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_section_header.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_tags_sheet.dart';
import 'package:flutter/material.dart';

/// A genre or a tag was tapped.
typedef OpenTheme = void Function(DiscoverBrowseKind kind, String name);

/// The pills of a title's genres, tinted with [accent], and of its [tags]
/// with how well each fits it; each opens the other titles that have it.
List<MediaDetailPill> mediaThemePills({
  required List<String> genres,
  required Iterable<MediaTag> tags,
  required Color accent,
  required OpenTheme onOpen,
  Color color = AppTheme.surfaceElevated,
}) => [
  for (final genre in genres)
    MediaDetailPill(
      label: genre,
      tint: accent,
      color: color,
      onTap: () => onOpen(DiscoverBrowseKind.genre, genre),
    ),
  for (final tag in tags)
    MediaDetailPill(
      label: tag.name,
      note: '${tag.rank}%',
      color: color,
      onTap: () => onOpen(DiscoverBrowseKind.tag, tag.name),
    ),
];

/// The title's genres and themes: two rows of them, and all in a sheet.
class MediaDetailTags extends StatelessWidget {
  const MediaDetailTags({
    super.key,
    required this.genres,
    required this.tags,
    required this.accent,
    required this.onOpen,
  });

  final List<String> genres;
  final List<MediaTag> tags;
  final Color accent;
  final OpenTheme onOpen;

  static const int _rows = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = tags.isEmpty
        ? l10n.genres
        : genres.isEmpty
        ? l10n.mediaTags
        : l10n.mediaGenresAndTags;
    final open = tags.where((tag) => !tag.isSpoiler);
    final pills = mediaThemePills(
      genres: genres,
      tags: open,
      accent: accent,
      onOpen: onOpen,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final fitting = countInRows(
          pills.map((pill) => pill.widthIn(context)),
          maxWidth: constraints.maxWidth,
          rows: _rows,
          spacing: MediaDetailPill.spacing,
        );
        final total = genres.length + tags.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MediaDetailSectionHeader(
              title: title,
              count: total,
              onOpen: fitting < total
                  ? () => showMediaTagsSheet(
                      context,
                      title: title,
                      genres: genres,
                      tags: tags,
                      accent: accent,
                      onOpen: onOpen,
                    )
                  : null,
            ),
            Wrap(
              spacing: MediaDetailPill.spacing,
              children: pills.take(fitting).toList(),
            ),
          ],
        );
      },
    );
  }
}
