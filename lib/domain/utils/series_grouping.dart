import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/domain/utils/season_number.dart';

/// Puts the seasons of a series together, following only sequels and
/// prequels: spin-offs and side stories would join whole franchises.
abstract final class SeriesGrouping {
  /// The series with two or more completed titles in [entries], by the media
  /// id of each of those titles.
  static Map<int, SeriesGroup> group(
    List<MediaListEntry> entries,
    SeriesLinks links,
  ) {
    final onList = {for (final entry in entries) entry.mediaId: entry};
    final parent = <int, int>{};
    int rootOf(int id) {
      var root = id;
      while (parent[root] != null) {
        root = parent[root]!;
      }
      while (parent[id] != null) {
        final next = parent[id]!;
        parent[id] = root;
        id = next;
      }
      return root;
    }

    for (final (a, b) in links.pairs) {
      final rootA = rootOf(a), rootB = rootOf(b);
      if (rootA != rootB) parent[rootB] = rootA;
    }
    final members = <int, Set<int>>{};
    for (final (a, b) in links.pairs) {
      (members[rootOf(a)] ??= {}).addAll([a, b]);
    }

    final groups = <int, SeriesGroup>{};
    for (final ids in members.values) {
      final completed = ids.where(
        (id) => onList[id]?.status == MediaListStatus.completed,
      );
      if (completed.length < 2) continue;
      final group = SeriesGroup(
        _numbered([
          for (final id in ids)
            if (onList[id]?.media ?? links.linked[id] case final media?)
              (media: media, entry: onList[id]),
        ]),
        extras: _extras(ids, onList, links),
      );
      for (final id in completed) {
        groups[id] = group;
      }
    }
    return groups;
  }

  static List<SeriesPart> _extras(
    Set<int> ids,
    Map<int, MediaListEntry> onList,
    SeriesLinks links,
  ) {
    final byId = <int, SeriesPart>{};
    for (final id in ids) {
      for (final relation in links.related[id] ?? const <MediaRelation>[]) {
        final extra = relation.media.id;
        if (ids.contains(extra) || byId.containsKey(extra)) continue;
        byId[extra] = SeriesPart(
          media: onList[extra]?.media ?? relation.media,
          entry: onList[extra],
          relation: relation,
        );
      }
    }
    return byId.values.toList()..sort((a, b) => _byDate(a.media, b.media));
  }

  static int _byDate(Media a, Media b) {
    final byDate = _dateOf(a).compareTo(_dateOf(b));
    return byDate != 0 ? byDate : a.id.compareTo(b.id);
  }

  static List<SeriesPart> _numbered(
    List<({Media media, MediaListEntry? entry})> titles,
  ) {
    titles.sort((a, b) => _byDate(a.media, b.media));
    final base = titles.first.media;
    final numbers = [
      for (final title in titles)
        // A film's "Part 2" is no season.
        title.media.format == 'MOVIE'
            ? null
            : SeasonNumbers.of(title.media.title, base: base.title),
    ];
    // The first one never says that it is the first.
    if (numbers.first == null &&
        base.format != 'MOVIE' &&
        numbers.any((number) => number?.season == 2)) {
      numbers[0] = (season: 1, part: null);
    }
    return [
      for (final (i, title) in titles.indexed)
        SeriesPart(
          media: title.media,
          entry: title.entry,
          // Two titles read as the same season: their own names tell more.
          number: numbers.where((n) => n == numbers[i]).length > 1
              ? null
              : numbers[i],
        ),
    ];
  }

  /// Unknown dates go last.
  static int _dateOf(Media media) {
    final year = media.startYear ?? media.seasonYear;
    if (year == null) return 99999999;
    return year * 10000 +
        (media.startMonth ?? 12) * 100 +
        (media.startDay ?? 31);
  }
}
