import 'package:anix/domain/models/media.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/l10n/media_info_labels.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_facts.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_following_section.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_makers.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_streaming_links.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_synopsis.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_tab_page.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_tags.dart';
import 'package:anix/ui/features/media_detail/views/widgets/open_person.dart';
import 'package:flutter/material.dart';

/// The first tab: what the title is about, who has it, who made it, where to
/// watch it and the titles near it. What a title lacks isn't there.
class MediaDetailOverview extends StatelessWidget {
  const MediaDetailOverview({
    super.key,
    required this.viewModel,
    required this.accent,
    required this.onOpenStreamingLink,
    this.waiting = const [],
    this.related,
  });

  final MediaDetailViewModel viewModel;
  final Color accent;
  final ValueChanged<String> onOpenStreamingLink;

  /// The progress or the error of the details, while they aren't here.
  final List<Widget> waiting;

  /// The relations and recommendations, once they may be built.
  final Widget? related;

  /// Rows that scroll sideways reach the screen's edges; the rest keeps off.
  Widget _inset(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: mediaDetailInset),
    child: child,
  );

  List<MediaMaker> _makers(BuildContext context, Media media) =>
      media.type == MediaType.anime
      ? [
          for (final studio in media.studios)
            (
              name: studio.name,
              isMain: studio.isMain,
              onTap: () => AppRoutes.studio(context, studio),
            ),
        ]
      : [
          for (final person in media.staff)
            if (person.isAuthor)
              (
                name: person.name,
                isMain: true,
                onTap: () => openStaffMember(context, person, media.id),
              ),
        ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = viewModel.media;
    final hasDetails = viewModel.hasDetails;
    final makers = _makers(context, media);
    final facts = hasDetails ? media.facts(l10n) : const <MediaFact>[];
    return MediaDetailTabPage(
      children: [
        if (hasDetails || media.cleanDescription.isNotEmpty)
          _inset(
            MediaDetailSynopsis(text: media.synopsis(l10n), accent: accent),
          ),
        if (viewModel.followingEntries.isNotEmpty)
          MediaDetailFollowingSection(
            media: media,
            entries: viewModel.followingEntries,
            accent: accent,
            onOpenUser: (name) => AppRoutes.userProfile(context, name),
          ),
        if (media.genres.isNotEmpty || media.tags.isNotEmpty)
          _inset(
            MediaDetailTags(
              genres: media.genres,
              tags: media.tags,
              accent: accent,
              onOpen: (kind, name) => AppRoutes.discoverBrowse(
                context,
                kind: kind,
                type: media.type,
                name: name,
              ),
            ),
          ),
        if (makers.isNotEmpty)
          _inset(
            MediaDetailMakers(
              title: media.type == MediaType.anime
                  ? l10n.mediaStudios
                  : l10n.mediaAuthors,
              makers: makers,
              accent: accent,
            ),
          ),
        if (media.streamingLinks.isNotEmpty)
          MediaDetailStreamingLinks(
            media: media,
            onOpenUrl: onOpenStreamingLink,
          ),
        if (facts.isNotEmpty)
          _inset(MediaDetailFacts(title: l10n.mediaInformation, facts: facts)),
        ...waiting,
        ?related,
      ],
    );
  }
}
