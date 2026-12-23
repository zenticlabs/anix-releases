import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';

/// The orders a list can take. Each list offers only some
/// ([ListSorts.optionsFor]); titles that lack what an order compares (no
/// score, no end date, nothing left to watch) go last either way.
enum ListSortOption {
  /// Last changed first. In the lists being watched, what is still to come
  /// (caught up, not out yet) goes last, soonest first.
  updated,

  /// Planned titles by how good a pick each is (see `PlannedSuggestions`);
  /// what is not out yet goes last, soonest first.
  recommended,

  /// The viewer's score; ties by end date.
  score,

  /// When the title was finished.
  completion,

  /// Fewest episodes or chapters left to watch first.
  remaining,
  communityScore,
  title,
}

/// Which orders each list offers, the first being its default.
abstract final class ListSorts {
  static List<ListSortOption> optionsFor(MediaListStatus? status) =>
      switch (status) {
        MediaListStatus.current || MediaListStatus.repeating => const [
          ListSortOption.updated,
          ListSortOption.remaining,
          ListSortOption.communityScore,
          ListSortOption.title,
        ],
        MediaListStatus.planning => const [
          ListSortOption.recommended,
          ListSortOption.updated,
          ListSortOption.communityScore,
          ListSortOption.title,
        ],
        MediaListStatus.completed => const [
          ListSortOption.score,
          ListSortOption.completion,
          ListSortOption.updated,
          ListSortOption.communityScore,
          ListSortOption.title,
        ],
        MediaListStatus.paused => const [
          ListSortOption.remaining,
          ListSortOption.updated,
          ListSortOption.communityScore,
          ListSortOption.title,
        ],
        MediaListStatus.dropped => const [
          ListSortOption.updated,
          ListSortOption.score,
          ListSortOption.communityScore,
          ListSortOption.title,
        ],
        // All and custom lists mix every status: best scored first.
        null => const [
          ListSortOption.score,
          ListSortOption.updated,
          ListSortOption.communityScore,
          ListSortOption.title,
        ],
      };

  /// The lists whose default the user can choose (null is All);
  /// Rewatching follows Watching, custom lists open by score.
  static const List<MediaListStatus?> configurable = [
    null,
    MediaListStatus.current,
    MediaListStatus.planning,
    MediaListStatus.completed,
    MediaListStatus.paused,
    MediaListStatus.dropped,
  ];

  /// Another user's lists: everything that needs no ranking of one's own.
  static const forOthers = [
    ListSortOption.updated,
    ListSortOption.score,
    ListSortOption.completion,
    ListSortOption.remaining,
    ListSortOption.communityScore,
    ListSortOption.title,
  ];

  /// The direction an order starts in: A to Z, fewest left first, the rest
  /// highest or latest first.
  static bool startsAscending(ListSortOption option) =>
      option == ListSortOption.title || option == ListSortOption.remaining;

  /// What a list opens with: the user's choice for it when the list offers
  /// it, else the list's own default.
  static ListSortOption defaultFor(
    MediaListStatus? status, [
    Map<MediaListStatus?, ListSortOption> chosen = const {},
  ]) {
    final key = status == MediaListStatus.repeating
        ? MediaListStatus.current
        : status;
    final options = optionsFor(status);
    final pick = chosen[key];
    return pick != null && options.contains(pick) ? pick : options.first;
  }
}

enum ListQuickFilter {
  all,
  newEpisodes,
  releasing,
  finished,
  notYetReleased,
  hiatus,
}

enum ListViewMode { list, grid }

class MediaListQuery {
  MediaListQuery._();

  /// Episodes or chapters out and not yet watched; null when unknown.
  static int? remaining(MediaListEntry entry) {
    final available = entry.media.airedEpisodes ?? entry.media.totalUnits;
    return available == null ? null : available - entry.progress;
  }

  static bool hasNewEpisode(MediaListEntry entry) {
    final aired = entry.media.airedEpisodes;
    return aired != null && aired > entry.progress;
  }

  /// The entry to open a list with, out of its [entries] in display order:
  /// the next one to continue, a planned one that changes with [day], or the
  /// first paused. Lists with nothing to do next have none. The [held] media
  /// count as one to continue, see `MyListViewModel.hold`.
  static MediaListEntry? highlight(
    List<MediaListEntry> entries,
    MediaListStatus? status, {
    required int day,
    Set<int> held = const {},
  }) {
    if (entries.isEmpty) return null;
    switch (status) {
      case MediaListStatus.current || MediaListStatus.repeating:
        return entries
                .where((e) => e.canStep || held.contains(e.mediaId))
                .firstOrNull ??
            entries.first;
      case MediaListStatus.planning:
        final ready = startable(entries);
        return ready.isEmpty ? null : ready[day % ready.length];
      case MediaListStatus.paused:
        return entries.first;
      case MediaListStatus.completed || MediaListStatus.dropped || null:
        return null;
    }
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

  /// [sinks] tells which entries the [ListSortOption.updated] and
  /// [ListSortOption.recommended] orders put last; null keeps them all
  /// together (lists that mix statuses). [recommendedRank] gives each
  /// entry id its place in the recommended order.
  static List<MediaListEntry> filterAndSort(
    List<MediaListEntry> statusEntries, {
    required ListQuickFilter quickFilter,
    String? formatFilter,
    Set<String> genreFilters = const {},
    Set<String> excludedGenres = const {},
    String searchQuery = '',
    required ListSortOption sortOption,
    required bool sortAscending,
    bool Function(MediaListEntry entry)? sinks,
    Map<int, int> recommendedRank = const {},
  }) {
    final base = statusEntries
        .where(
          (entry) => matchesFilters(
            entry,
            quickFilter: quickFilter,
            formatFilter: formatFilter,
            genreFilters: genreFilters,
            excludedGenres: excludedGenres,
            searchQuery: searchQuery,
          ),
        )
        .toList();
    return sort(
      base,
      by: sortOption,
      ascending: sortAscending,
      sinks: sinks,
      recommendedRank: recommendedRank,
    );
  }

  /// [entries] in the order [by], see [filterAndSort].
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

    // Titles the order can't place: last, whichever way it runs.
    bool lacks(MediaListEntry e) => switch (by) {
      ListSortOption.score => e.score <= 0,
      ListSortOption.completion => e.completedAt.isEmpty,
      ListSortOption.remaining => (remaining(e) ?? 0) <= 0,
      ListSortOption.communityScore => e.media.averageScore == null,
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
          return b.media.title.userPreferred.toLowerCase().compareTo(
            a.media.title.userPreferred.toLowerCase(),
          );
      }
    }

    final sinksHere =
        sinks != null &&
        (by == ListSortOption.updated || by == ListSortOption.recommended);
    return entries.toList()..sort((a, b) {
      if (sinksHere) {
        final aSinks = sinks(a);
        if (aSinks != sinks(b)) return aSinks ? 1 : -1;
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

  static String formatScoreValue(double score, {String? scoreFormat}) {
    if (score <= 0) return '-';
    if (scoreFormat == 'POINT_100') {
      return '${score.round()}%';
    }
    final formatted = score % 1 == 0
        ? score.toInt().toString()
        : score.toStringAsFixed(1);
    if (scoreFormat == 'POINT_5') {
      return '$formatted/5';
    }
    if (scoreFormat == 'POINT_3') {
      return '${score.round()}/3';
    }
    return formatted;
  }
}
