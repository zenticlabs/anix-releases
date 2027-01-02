/// Reads AniList's answers about a whole list (`MediaListCollection`) for
/// `MediaRepository`.
library;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/media_standing.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// What the titles of a list follow or are followed by.
SeriesLinks parseSeriesLinks(
  Map<String, dynamic> data,
  MediaType type, {
  required bool showsAdult,
}) {
  final pairs = <(int, int)>[];
  final asked = <int>{};
  final linked = <int, Media>{};
  final related = <int, List<MediaRelation>>{};
  for (final list in data.object('MediaListCollection').objects('lists')) {
    for (final entry in list.objects('entries')) {
      final id = entry.integer('mediaId');
      if (!asked.add(id)) continue;
      for (final edge
          in entry.object('media').object('relations').objects('edges')) {
        final relation = MediaRelation.fromEdgeJson(edge);
        final isSeason = const {
          'SEQUEL',
          'PREQUEL',
        }.contains(relation.relationType);
        if (!isSeason && !SeriesLinks.extras.contains(relation.relationType)) {
          continue;
        }
        final media = relation.media;
        if (media.id <= 0 || media.type != type || media.format == 'MUSIC') {
          continue;
        }
        final isShown = !media.isAdult || showsAdult;
        if (!isSeason) {
          if (isShown) (related[id] ??= []).add(relation);
          continue;
        }
        // Titles already on the list stay whole: only their link matters.
        pairs.add((id, media.id));
        if (isShown) linked[media.id] = media;
      }
    }
  }
  return SeriesLinks(
    pairs: pairs,
    asked: asked,
    linked: linked,
    related: related,
  );
}

/// Each entry once, with the user's own lists it is on.
List<MediaListEntry> parseUserList(Map<String, dynamic> data) {
  final byMediaId = <int, MediaListEntry>{};
  final customLists = <int, List<String>>{};
  for (final list in data.object('MediaListCollection').objects('lists')) {
    final isCustom = list.flag('isCustomList');
    final name = list.text('name');
    for (final entry in list.objects('entries').map(MediaListEntry.fromJson)) {
      if (isCustom && name.isNotEmpty) {
        (customLists[entry.mediaId] ??= []).add(name);
      }
      // Prefer standard list entry if a media also appears in a custom list.
      if (!byMediaId.containsKey(entry.mediaId) || !isCustom) {
        byMediaId[entry.mediaId] = entry;
      }
    }
  }

  return [
    for (final entry in byMediaId.values)
      customLists[entry.mediaId] == null
          ? entry
          : entry.copyWith(customLists: customLists[entry.mediaId]),
  ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
}

/// The tags of each title by media id, without those that spoil it or barely
/// fit it.
Map<int, Set<String>> parseListTags(
  Map<String, dynamic> data, {
  required bool showsAdult,
}) => {
  for (final list in data.object('MediaListCollection').objects('lists'))
    for (final entry in list.objects('entries'))
      entry.integer('mediaId'): {
        for (final tag in MediaTag.listFromJson([
          for (final tag in entry.object('media').objects('tags'))
            if (showsAdult || !tag.flag('isAdult')) tag,
        ]))
          if (!tag.isSpoiler && tag.rank >= MediaTag.minRankToFilter) tag.name,
      },
};
