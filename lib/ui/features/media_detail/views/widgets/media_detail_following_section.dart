import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:anix/ui/features/media_detail/views/widgets/following_entry_card.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_section_header.dart';
import 'package:flutter/material.dart';

/// How the people the viewer follows have this title on their lists.
class MediaDetailFollowingSection extends StatelessWidget {
  const MediaDetailFollowingSection({
    super.key,
    required this.media,
    required this.entries,
    required this.accent,
    required this.onOpenUser,
  });

  final Media media;
  final List<FollowingMediaEntry> entries;
  final Color accent;
  final ValueChanged<String> onOpenUser;

  static const _inset = EdgeInsets.symmetric(horizontal: mediaDetailInset);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: _inset,
        child: MediaDetailSectionHeader(
          title: context.l10n.detailFollowingTitle,
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: _inset,
        child: Row(
          spacing: 8,
          children: [
            for (final entry in entries)
              FollowingEntryCard(
                entry: entry,
                media: media,
                accent: accent,
                onTap: () => onOpenUser(entry.user.name),
              ),
          ],
        ),
      ),
    ],
  );
}
