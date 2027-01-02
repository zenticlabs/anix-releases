import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/list_sorts.dart';

export 'package:anix/domain/utils/list_sorts.dart';

enum ListQuickFilter {
  all,
  newEpisodes,
  releasing,
  finished,
  notYetReleased,
  hiatus,
}

/// How a list shows its titles.
enum ListViewMode {
  /// Cards with every detail.
  list,

  /// Low cards: more titles in sight.
  compact,

  /// Covers.
  grid;

  bool get hasCards => this != grid;
}

class MediaListQuery {
  MediaListQuery._();

  /// Episodes or chapters out and not yet watched; null when unknown.
  static int? remaining(MediaListEntry entry) {
    final available = entry.media.airedEpisodes ?? entry.media.totalUnits;
    return available == null ? null : available - entry.progress;
  }

  /// How long the whole title is: minutes of an anime, chapters of a manga;
  /// null when unknown.
  static int? length(Media media) {
    final units = media.totalUnits;
    if (units == null || media.type == MediaType.manga) return units;
    return units * (media.duration ?? _usualMinutes);
  }

  static const int _usualMinutes = 24;

  static bool hasNewEpisode(MediaListEntry entry) {
    final aired = entry.media.airedEpisodes;
    return aired != null && aired > entry.progress;
  }

  /// The entry changed last, if any.
  static MediaListEntry? latest(List<MediaListEntry> entries) => entries.isEmpty
      ? null
      : entries.reduce((a, b) => b.updatedAt > a.updatedAt ? b : a);

  /// Planned titles that can be started now (already released).
  static List<MediaListEntry> startable(List<MediaListEntry> allEntries) => [
    for (final entry in allEntries)
      if (entry.status == MediaListStatus.planning && entry.media.isReleased)
        entry,
  ];

  static List<MediaListEntry> entriesForStatus(
    List<MediaListEntry> allEntries,
    MediaListStatus? status,
  ) {
    if (status == null) return allEntries;
    return allEntries.where((entry) {
      if (status == MediaListStatus.current) {
        return entry.status == MediaListStatus.current ||
            entry.status == MediaListStatus.repeating;
      }
      return entry.status == status;
    }).toList();
  }

  /// The user's own lists, by name, with how many titles each holds, in
  /// the order AniList gives them.
  static Map<String, int> customListCounts(List<MediaListEntry> entries) {
    final counts = <String, int>{};
    for (final entry in entries) {
      for (final name in entry.customLists) {
        counts[name] = (counts[name] ?? 0) + 1;
      }
    }
    return counts;
  }

  static int countForStatus(
    List<MediaListEntry> allEntries,
    MediaListStatus? status,
  ) {
    if (status == null) return allEntries.length;
    var count = 0;
    for (final e in allEntries) {
      if (status == MediaListStatus.current) {
        if (e.status == MediaListStatus.current ||
            e.status == MediaListStatus.repeating) {
          count++;
        }
      } else if (e.status == status) {
        count++;
      }
    }
    return count;
  }

  static List<String> availableFormats(List<MediaListEntry> entries) =>
      availableFormatsFromMedia(entries.map((e) => e.media));

  static List<String> availableFormatsFromMedia(Iterable<Media> items) {
    final counts = <String, int>{};
    for (final media in items) {
      final fmt = media.format;
      if (fmt != null && fmt.isNotEmpty) {
        counts[fmt] = (counts[fmt] ?? 0) + 1;
      }
    }
    final list = counts.keys.toList()
      ..sort((a, b) => (counts[b] ?? 0).compareTo(counts[a] ?? 0));
    return list;
  }

  /// How many of [entries] have each genre.
  static Map<String, int> genreCounts(List<MediaListEntry> entries) =>
      genreCountsFromMedia(entries.map((e) => e.media));

  static Map<String, int> genreCountsFromMedia(Iterable<Media> items) {
    final counts = <String, int>{};
    for (final media in items) {
      for (final genre in media.genres) {
        if (genre.trim().isEmpty) continue;
        counts[genre] = (counts[genre] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// How many of [entries] have each tag, by [tagsByMedia].
  static Map<String, int> tagCounts(
    Iterable<MediaListEntry> entries,
    Map<int, Set<String>> tagsByMedia,
  ) {
    final counts = <String, int>{};
    for (final entry in entries) {
      for (final tag in tagsByMedia[entry.mediaId] ?? const <String>{}) {
        counts[tag] = (counts[tag] ?? 0) + 1;
      }
    }
    return counts;
  }

  static bool matchesFilters(
    MediaListEntry entry, {
    required ListQuickFilter quickFilter,
    String? formatFilter,
    Set<String> genreFilters = const {},
    Set<String> excludedGenres = const {},
    String searchQuery = '',
  }) {
    switch (quickFilter) {
      case ListQuickFilter.all:
        break;
      case ListQuickFilter.releasing:
        if (entry.media.status != 'RELEASING') return false;
      case ListQuickFilter.newEpisodes:
        if (!hasNewEpisode(entry)) return false;
      case ListQuickFilter.finished:
        if (entry.media.status != 'FINISHED') return false;
      case ListQuickFilter.notYetReleased:
        if (entry.media.status != 'NOT_YET_RELEASED') return false;
      case ListQuickFilter.hiatus:
        if (entry.media.status != 'HIATUS') return false;
    }
    if (formatFilter != null && entry.media.format != formatFilter) {
      return false;
    }
    // Every picked genre must be on the title (narrows, like AniList).
    if (!genreFilters.every(entry.media.genres.contains)) {
      return false;
    }
    if (excludedGenres.any(entry.media.genres.contains)) return false;
    return entry.media.title.matches(searchQuery.trim().toLowerCase());
  }

  /// [entries] in the order [by]. [sinks] tells which ones the
  /// [ListSortOption.updated] and [ListSortOption.recommended] orders put last;
  /// null keeps them all together (lists that mix statuses). [recommendedRank]
  /// gives each entry id its place in the recommended order.
  static List<MediaListEntry> sort(
    Iterable<MediaListEntry> entries, {
    required ListSortOption by,
    required bool ascending,
    bool Function(MediaListEntry entry)? sinks,
    Map<int, int> recommendedRank = const {},
  }) {
    int completedKey(MediaListEntry e) {
      final d = e.completedAt;
      return d.isEmpty
          ? 0
          : d.year! * 10000 + (d.month ?? 0) * 100 + (d.day ?? 0);
    }

    int releaseKey(MediaListEntry e) =>
        (e.media.startYear ?? 0) * 10000 +
        (e.media.startMonth ?? 0) * 100 +
        (e.media.startDay ?? 0);

    final sorted = entries.toList();
    // Worked out once per title: a sort compares each one some ten times.
    final names = {
      if (by == ListSortOption.title)
        for (final entry in sorted)
          entry: entry.media.title.userPreferred.toLowerCase(),
    };
    final sinking = {
      if (sinks != null &&
          (by == ListSortOption.updated || by == ListSortOption.recommended))
        for (final entry in sorted)
          if (sinks(entry)) entry,
    };

    // Titles the order can't place: last, whichever way it runs.
    bool lacks(MediaListEntry e) => switch (by) {
      ListSortOption.score => e.score <= 0,
      ListSortOption.completion => e.completedAt.isEmpty,
      ListSortOption.remaining => (remaining(e) ?? 0) <= 0,
      ListSortOption.communityScore => e.media.averageScore == null,
      ListSortOption.nextEpisode => e.media.nextAiringEpisode == null,
      ListSortOption.length => length(e.media) == null,
      ListSortOption.added => e.createdAt == 0,
      ListSortOption.release => e.media.startYear == null,
      ListSortOption.popularity => e.media.popularity == null,
      _ => false,
    };

    // Highest, latest or best first; flipped when ascending.
    int compareDesc(MediaListEntry a, MediaListEntry b) {
      switch (by) {
        case ListSortOption.updated:
          return b.updatedAt.compareTo(a.updatedAt);
        case ListSortOption.recommended:
          const unranked = 1 << 30;
          return (recommendedRank[a.id] ?? unranked).compareTo(
            recommendedRank[b.id] ?? unranked,
          );
        case ListSortOption.score:
          return b.score.compareTo(a.score);
        case ListSortOption.completion:
          return completedKey(b).compareTo(completedKey(a));
        case ListSortOption.remaining:
          return (remaining(b) ?? 0).compareTo(remaining(a) ?? 0);
        case ListSortOption.communityScore:
          return (b.media.averageScore ?? -1).compareTo(
            a.media.averageScore ?? -1,
          );
        case ListSortOption.title:
          return names[b]!.compareTo(names[a]!);
        case ListSortOption.nextEpisode:
          return b.media.nextAiringEpisode!.airingAt.compareTo(
            a.media.nextAiringEpisode!.airingAt,
          );
        case ListSortOption.length:
          return length(b.media)!.compareTo(length(a.media)!);
        case ListSortOption.added:
          return b.createdAt.compareTo(a.createdAt);
        case ListSortOption.release:
          return releaseKey(b).compareTo(releaseKey(a));
        case ListSortOption.popularity:
          return b.media.popularity!.compareTo(a.media.popularity!);
      }
    }

    return sorted..sort((a, b) {
      if (sinking.isNotEmpty) {
        final aSinks = sinking.contains(a);
        if (aSinks != sinking.contains(b)) return aSinks ? 1 : -1;
        if (aSinks) {
          final aAir = a.media.nextAiringEpisode?.airingAt;
          final bAir = b.media.nextAiringEpisode?.airingAt;
          if (aAir != null && bAir != null) return aAir.compareTo(bAir);
          if (aAir != null || bAir != null) return aAir != null ? -1 : 1;
        }
      }
      final aLacks = lacks(a);
      if (aLacks != lacks(b)) return aLacks ? 1 : -1;
      if (!aLacks) {
        final raw = compareDesc(a, b);
        if (raw != 0) return ascending ? -raw : raw;
        // Equal scores: the one finished last first.
        if (by == ListSortOption.score) {
          final byEnd = completedKey(b).compareTo(completedKey(a));
          if (byEnd != 0) return byEnd;
        }
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }
}
