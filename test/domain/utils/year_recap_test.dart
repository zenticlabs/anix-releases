import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/year_recap.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/year_samples.dart';

YearRecap _recap(List<MediaListEntry> entries, {Set<int> hearts = const {}}) =>
    YearRecap.of(
      entries,
      year: 2026,
      scoreFormat: 'POINT_10',
      favouriteIds: hearts,
    );

void main() {
  test('counts only what was finished in the year and may be shown', () {
    final recap = _recap([
      finished(1, month: 7, genres: ['Drama', 'Action']),
      finished(2, month: 7, genres: ['Action']),
      finished(3, month: null, status: MediaListStatus.repeating),
      finished(4, type: MediaType.manga, units: 80),
      finished(5, year: 2025),
      finished(6, isAdult: true),
      finished(7, isPrivate: true),
      finished(8, status: MediaListStatus.dropped),
    ]);

    expect(recap.count, 4);
    expect((recap.animeCount, recap.mangaCount), (3, 1));
    expect(recap.animeMinutes, 3 * 12 * 25);
    expect(recap.animeHours, 15);
    expect(recap.chapters, 80);
    expect(recap.genres, [
      (name: 'Action', count: 2),
      (name: 'Drama', count: 1),
    ]);
    expect(recap.months[6].count, 2);
    expect(recap.busiestMonth, 7);
    expect(recap.months.fold(0, (sum, month) => sum + month.count), 3);
  });

  test('ranks by score, then their hearts, then what most people like', () {
    final recap = _recap(
      [
        finished(1, score: 9, averageScore: 90),
        finished(2, score: 9, averageScore: 70),
        finished(3, score: 9, averageScore: 80),
        finished(4, score: 10),
      ],
      hearts: {2},
    );
    expect(recap.ranked.map((t) => t.media.id), [4, 2, 1, 3]);
    expect(recap.ranked.first.score, 10);
    expect(recap.months.first.best?.id, 4);
    expect(recap.hasFavourite, isTrue);
  });

  test('without a score or a heart nothing is called a favourite', () {
    expect(_recap([finished(1)]).hasFavourite, isFalse);
    expect(_recap([finished(1)], hearts: {1}).hasFavourite, isTrue);
    expect(_recap(const []).busiestMonth, isNull);
  });

  test('looks back in December and January only', () {
    expect(YearRecap.yearInSeason(DateTime(2026, 11, 30)), isNull);
    expect(YearRecap.yearInSeason(DateTime(2026, 12)), 2026);
    expect(YearRecap.yearInSeason(DateTime(2027, 1, 31)), 2026);
    expect(YearRecap.yearInSeason(DateTime(2027, 2)), isNull);
  });
}
