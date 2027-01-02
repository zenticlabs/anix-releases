import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/planned_suggestions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_entries.dart';

void main() {
  final now = DateTime(2026, 12, 17, 9);

  MediaListEntry planned(
    int id, {
    List<String> genres = const ['Drama'],
    int? episodes = 24,
    int? averageScore = 75,
  }) => sampleEntry(
    id: id,
    status: MediaListStatus.planning,
    score: 0,
    progress: 0,
    genres: genres,
    episodes: episodes,
    averageScore: averageScore,
  );

  List<int> ids(List<MediaListEntry> entries) => [
    for (final e in entries) e.id,
  ];

  test('puts first the genres the user rated above their average', () {
    final list = [
      sampleEntry(
        id: 1,
        status: MediaListStatus.completed,
        score: 9,
        genres: const ['Romance'],
      ),
      sampleEntry(
        id: 2,
        status: MediaListStatus.completed,
        score: 4,
        genres: const ['Action'],
      ),
      planned(10, genres: const ['Action']),
      planned(11, genres: const ['Romance']),
    ];
    expect(ids(PlannedSuggestions.rank(list, now: now)), [11, 10]);
  });

  test('puts short, well-liked series before long, middling ones', () {
    final list = [
      planned(10, episodes: 100, averageScore: 60),
      planned(11, episodes: 12, averageScore: 90),
    ];
    expect(ids(PlannedSuggestions.rank(list, now: now)), [11, 10]);
  });

  test('keeps the same order all day and changes it over the days', () {
    final list = [for (var id = 10; id < 20; id++) planned(id)];
    final morning = ids(PlannedSuggestions.rank([...list], now: now));
    final night = ids(
      PlannedSuggestions.rank([...list], now: DateTime(2026, 12, 17, 23, 50)),
    );
    expect(night, morning);
    final firsts = {
      for (var day = 1; day <= 10; day++)
        PlannedSuggestions.rank([
          ...list,
        ], now: DateTime(2026, 12, day)).first.id,
    };
    expect(firsts.length, greaterThan(1));
  });

  test('leaves out what is not out yet', () {
    final list = [
      planned(10),
      sampleEntry(
        id: 11,
        status: MediaListStatus.planning,
        mediaStatus: 'NOT_YET_RELEASED',
      ),
    ];
    expect(ids(PlannedSuggestions.rank(list, now: now)), [10]);
  });

  test('ranks what can be continued too, less left counting as shorter', () {
    MediaListEntry watching(int id, {required int progress}) => sampleEntry(
      id: id,
      score: 0,
      progress: progress,
      episodes: 60,
      averageScore: 75,
      genres: const ['Drama'],
    );
    final ranked = ids(
      PlannedSuggestions.rankOpen([
        watching(1, progress: 5),
        watching(2, progress: 55),
        // Nothing left to watch, or finished.
        watching(3, progress: 60),
        sampleEntry(id: 4, status: MediaListStatus.completed, progress: 13),
        planned(5, episodes: 100),
      ], now: now),
    );
    expect(ranked, unorderedEquals([1, 2, 5]));
    expect(ranked.indexOf(2), lessThan(ranked.indexOf(1)));
  });
}
