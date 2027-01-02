import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/sample_entries.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('orders', () {
    List<int> order(
      List<MediaListEntry> entries,
      ListSortOption option, {
      bool? ascending,
      Map<int, int> rank = const {},
    }) => [
      for (final e in MediaListQuery.sort(
        entries,
        by: option,
        ascending: ascending ?? ListSorts.startsAscending(option),
        recommendedRank: rank,
      ))
        e.id,
    ];

    test('remaining: fewest left first, nothing left or unknown last', () {
      final entries = [
        sampleEntry(id: 1, progress: 2, episodes: 24), // 22 left
        sampleEntry(id: 2, progress: 10, episodes: 12), // 2 left
        sampleEntry(id: 3, progress: 12, episodes: 12), // none
        sampleEntry(id: 4, progress: 3, episodes: null), // unknown
        sampleEntry(id: 5, progress: 50, episodes: 100), // 50 left
      ];
      expect(order(entries, ListSortOption.remaining), [2, 1, 5, 3, 4]);
      expect(order(entries, ListSortOption.remaining, ascending: false), [
        5,
        1,
        2,
        3,
        4,
      ]);
    });

    test('score: ties by end date, unscored last either way', () {
      MediaListEntry done(int id, double score, int? month) =>
          sampleEntry(id: id, score: score).copyWith(
            completedAt: month == null
                ? FuzzyDate.empty
                : FuzzyDate(year: 2026, month: month, day: 1),
          );
      final entries = [
        done(1, 8, 3),
        done(2, 0, 9),
        done(3, 8, 7),
        done(4, 9, 1),
      ];
      expect(order(entries, ListSortOption.score), [4, 3, 1, 2]);
      expect(order(entries, ListSortOption.score, ascending: true), [
        3,
        1,
        4,
        2,
      ]);
      expect(order(entries, ListSortOption.completion), [2, 3, 1, 4]);
    });

    test('recommended follows the given ranking', () {
      final entries = [
        for (var id = 1; id <= 3; id++)
          sampleEntry(id: id, status: MediaListStatus.planning),
      ];
      expect(
        order(entries, ListSortOption.recommended, rank: {3: 0, 1: 1, 2: 2}),
        [3, 1, 2],
      );
    });

    test('next episode, length, added, release and popularity', () {
      MediaListEntry of(
        int id, {
        int? airingAt,
        int? episodes,
        int? duration,
        int createdAt = 0,
        int? year,
        int? month,
        int? popularity,
      }) => MediaListEntry(
        id: id,
        mediaId: id,
        status: MediaListStatus.planning,
        score: 0,
        progress: 0,
        createdAt: createdAt,
        media: Media(
          id: id,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'T$id'),
          episodes: episodes,
          duration: duration,
          startYear: year,
          startMonth: month,
          popularity: popularity,
          nextAiringEpisode: airingAt == null
              ? null
              : AiringEpisode(episode: 2, airingAt: airingAt),
        ),
      );
      final entries = [
        // A film of 120 minutes against 12 episodes of 5 (60).
        of(1, airingAt: 300, episodes: 1, duration: 120, createdAt: 5),
        of(2, airingAt: 100, episodes: 12, duration: 5, year: 2020, month: 4),
        of(3, createdAt: 9, year: 2020, month: 10, popularity: 10),
        of(4, airingAt: 200, episodes: 24, year: 2024, popularity: 99),
      ];
      expect(order(entries, ListSortOption.nextEpisode), [2, 4, 1, 3]);
      expect(order(entries, ListSortOption.length), [2, 1, 4, 3]);
      expect(order(entries, ListSortOption.length, ascending: false), [
        4,
        1,
        2,
        3,
      ]);
      expect(order(entries, ListSortOption.added).take(2), [3, 1]);
      expect(order(entries, ListSortOption.release), [4, 3, 2, 1]);
      expect(order(entries, ListSortOption.popularity).take(2), [4, 3]);
    });

    test('each list offers at most seven, the default included', () {
      for (final status in [null, ...MediaListStatus.values]) {
        final options = ListSorts.optionsFor(status);
        expect(options.length, lessThanOrEqualTo(7));
        expect(options.toSet().length, options.length);
        expect(options, contains(ListSorts.defaultFor(status)));
      }
      expect(
        ListSorts.optionsFor(MediaListStatus.current, type: MediaType.manga),
        isNot(contains(ListSortOption.nextEpisode)),
      );
      // A pick only for anime leaves manga in the list's own default.
      expect(
        ListSorts.defaultFor(
          MediaListStatus.current,
          type: MediaType.manga,
          chosen: {MediaListStatus.current: ListSortOption.nextEpisode},
        ),
        ListSortOption.updated,
      );
    });

    test('each list opens in its own order', () {
      expect(
        ListSorts.defaultFor(MediaListStatus.completed),
        ListSortOption.completion,
      );
      expect(
        ListSorts.defaultFor(MediaListStatus.paused),
        ListSortOption.updated,
      );
      expect(
        ListSorts.defaultFor(MediaListStatus.planning),
        ListSortOption.recommended,
      );
      expect(ListSorts.defaultFor(null), ListSortOption.recommended);
      expect(
        ListSorts.defaultFor(
          MediaListStatus.repeating,
          chosen: {MediaListStatus.current: ListSortOption.title},
        ),
        ListSortOption.title,
      );
      // A pick the list doesn't offer falls back to its own default.
      expect(
        ListSorts.defaultFor(
          MediaListStatus.dropped,
          chosen: {MediaListStatus.dropped: ListSortOption.remaining},
        ),
        ListSortOption.updated,
      );
      expect(
        ListSorts.optionsFor(MediaListStatus.completed),
        isNot(contains(ListSortOption.remaining)),
      );
    });
  });

  test('several genres narrow: a title must have all of them', () {
    final both = sampleEntry(id: 1, genres: const ['Action', 'Drama']);
    final actionOnly = sampleEntry(id: 2, genres: const ['Action']);
    bool matches(MediaListEntry e, Set<String> genres) =>
        MediaListQuery.matchesFilters(
          e,
          quickFilter: ListQuickFilter.all,
          genreFilters: genres,
        );

    expect(matches(actionOnly, const {}), isTrue);
    expect(matches(actionOnly, {'Action'}), isTrue);
    expect(matches(both, {'Action', 'Drama'}), isTrue);
    expect(matches(actionOnly, {'Action', 'Drama'}), isFalse);
  });

  group('what is still to come', () {
    MediaListEntry entry(
      int id,
      MediaListStatus status, {
      int progress = 0,
      double score = 0,
      int? airsInDays,
    }) => MediaListEntry(
      id: id,
      mediaId: id,
      status: status,
      score: score,
      progress: progress,
      media: Media(
        id: id,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: '$id'),
        nextAiringEpisode: airsInDays == null
            ? null
            : AiringEpisode(
                episode: 11,
                airingAt:
                    DateTime.now()
                        .add(Duration(days: airsInDays))
                        .millisecondsSinceEpoch ~/
                    1000,
              ),
      ),
    );

    test('caught up until the next episode airs', () {
      const current = MediaListStatus.current;
      expect(entry(1, current, progress: 10, airsInDays: 3).isCaughtUp, isTrue);
      // It already aired: the list is just out of date.
      expect(
        entry(1, current, progress: 10, airsInDays: -1).isCaughtUp,
        isFalse,
      );
    });

    test('the updated order leaves what is still to come last', () {
      const current = MediaListStatus.current;
      final entries = [
        entry(1, current, progress: 10, airsInDays: 5),
        entry(2, current, progress: 10, airsInDays: 2),
        entry(3, current),
        entry(4, current, progress: 8, airsInDays: 5),
      ];
      List<int> order(Set<int> held) => [
        for (final e in MediaListQuery.sort(
          entries,
          by: ListSortOption.updated,
          ascending: false,
          sinks: (e) => e.isWaiting && !held.contains(e.id),
        ))
          e.id,
      ];
      expect(order({}), [3, 4, 2, 1]);
      // Just caught up, can still be undone: stays where it was.
      expect(order({1}), [1, 3, 4, 2]);
    });
  });

  group('more filters', () {
    MediaListEntry titled(int id, List<String> genres, int? year) =>
        MediaListEntry(
          id: id,
          mediaId: id,
          status: MediaListStatus.current,
          score: 0,
          progress: 0,
          customLists: id.isEven ? const ['Classics'] : const [],
          media: Media(
            id: id,
            type: MediaType.anime,
            title: MediaTitle(userPreferred: 'T$id'),
            genres: genres,
            seasonYear: year,
          ),
        );
    final entries = [
      titled(1, ['Action'], 2010),
      titled(2, ['Action', 'Horror'], 2015),
      titled(3, ['Drama'], 2020),
      titled(4, ['Comedy'], null),
    ];
    List<int> ids({Set<String> excluded = const {}, int? from, int? to}) => [
      for (final e in entries)
        if (MediaListQuery.matchesFilters(
          e,
          quickFilter: ListQuickFilter.all,
          excludedGenres: excluded,
        ))
          e.id,
    ];

    test('a left-out genre hides every title that has it', () {
      expect(ids(excluded: {'Horror'}), [1, 3, 4]);
    });

    test('own lists and genres are counted from the entries', () {
      expect(MediaListQuery.customListCounts(entries), {'Classics': 2});
      expect(MediaListQuery.genreCounts(entries), {
        'Action': 2,
        'Horror': 1,
        'Drama': 1,
        'Comedy': 1,
      });
    });
  });
}
