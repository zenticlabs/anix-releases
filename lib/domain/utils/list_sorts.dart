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

  /// The next one to air first.
  nextEpisode,

  /// How long the whole title is, the shortest first.
  length,

  /// When it was put on the list.
  added,

  /// When the title came out.
  release,

  /// How many people have it on their list.
  popularity,
}

/// Which orders each list offers, and the one it opens in.
abstract final class ListSorts {
  /// Always in this sequence: only what tells the titles of that list apart.
  static List<ListSortOption> optionsFor(
    MediaListStatus? status, {
    MediaType type = MediaType.anime,
  }) => switch (status) {
    MediaListStatus.current || MediaListStatus.repeating => [
      ListSortOption.recommended,
      if (type == MediaType.anime) ListSortOption.nextEpisode,
      ListSortOption.remaining,
      ListSortOption.updated,
      ListSortOption.score,
      ListSortOption.communityScore,
      ListSortOption.title,
    ],
    MediaListStatus.planning => const [
      ListSortOption.recommended,
      ListSortOption.length,
      ListSortOption.added,
      ListSortOption.communityScore,
      ListSortOption.popularity,
      ListSortOption.release,
      ListSortOption.title,
    ],
    MediaListStatus.completed => const [
      ListSortOption.updated,
      ListSortOption.completion,
      ListSortOption.score,
      ListSortOption.communityScore,
      ListSortOption.release,
      ListSortOption.title,
    ],
    MediaListStatus.paused => const [
      ListSortOption.recommended,
      ListSortOption.remaining,
      ListSortOption.updated,
      ListSortOption.score,
      ListSortOption.communityScore,
      ListSortOption.title,
    ],
    MediaListStatus.dropped => const [
      ListSortOption.updated,
      ListSortOption.score,
      ListSortOption.communityScore,
      ListSortOption.title,
    ],
    null => const [
      ListSortOption.recommended,
      ListSortOption.updated,
      ListSortOption.score,
      ListSortOption.communityScore,
      ListSortOption.release,
      ListSortOption.title,
    ],
  };

  /// Whether an order can be turned around: the worst picks first help nobody.
  static bool hasDirection(ListSortOption option) =>
      option != ListSortOption.recommended;

  /// The lists whose default the user can choose (null is All);
  /// Rewatching follows Watching, custom lists open in [forCustomLists].
  static const List<MediaListStatus?> configurable = [
    null,
    MediaListStatus.current,
    MediaListStatus.planning,
    MediaListStatus.completed,
    MediaListStatus.paused,
    MediaListStatus.dropped,
  ];

  /// They mix every status: best scored first.
  static const forCustomLists = ListSortOption.score;

  /// Another user's lists: everything that needs no ranking of one's own.
  static const forOthers = [
    ListSortOption.updated,
    ListSortOption.score,
    ListSortOption.completion,
    ListSortOption.remaining,
    ListSortOption.communityScore,
    ListSortOption.title,
  ];

  /// The direction an order starts in: A to Z, fewest left, shortest and next
  /// to air first, the rest highest or latest first.
  static bool startsAscending(ListSortOption option) => switch (option) {
    ListSortOption.title ||
    ListSortOption.remaining ||
    ListSortOption.nextEpisode ||
    ListSortOption.length => true,
    _ => false,
  };

  /// What a list opens with: the user's choice for it when the list offers
  /// it, else the list's own default.
  static ListSortOption defaultFor(
    MediaListStatus? status, {
    MediaType type = MediaType.anime,
    Map<MediaListStatus?, ListSortOption> chosen = const {},
  }) {
    final key = status == MediaListStatus.repeating
        ? MediaListStatus.current
        : status;
    final pick = chosen[key];
    if (pick != null && optionsFor(status, type: type).contains(pick)) {
      return pick;
    }
    return switch (status) {
      MediaListStatus.planning || null => ListSortOption.recommended,
      MediaListStatus.completed => ListSortOption.completion,
      _ => ListSortOption.updated,
    };
  }
}
