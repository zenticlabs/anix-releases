import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/finished_titles_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  MediaListEntry done({
    MediaType type = MediaType.anime,
    int? units = 28,
    int? minutes = 24,
    double score = 0,
    FuzzyDate from = FuzzyDate.empty,
    FuzzyDate to = FuzzyDate.empty,
  }) => MediaListEntry(
    id: 1,
    mediaId: 1,
    status: MediaListStatus.completed,
    score: score,
    progress: 12,
    repeat: 3,
    startedAt: from,
    completedAt: to,
    media: Media(
      id: 1,
      type: type,
      title: const MediaTitle(userPreferred: 'Title'),
      episodes: type == MediaType.anime ? units : null,
      chapters: type == MediaType.manga ? units : null,
      duration: minutes,
    ),
  );

  test('the mean is of the scores given', () {
    expect(
      FinishedTitlesSummary.meanOf([done(score: 9), done(score: 8), done()]),
      8.5,
    );
    expect(FinishedTitlesSummary.meanOf(const []), 0);
  });

  test('how long a title takes, when it can be known', () {
    expect(FinishedTitlesSummary.minutesOf(done()), 28 * 24);
    expect(FinishedTitlesSummary.minutesOf(done(units: null)), 12 * 24);
    expect(FinishedTitlesSummary.minutesOf(done(minutes: null)), isNull);
    final manga = done(type: MediaType.manga, units: 120);
    expect(FinishedTitlesSummary.minutesOf(manga), isNull);
    expect(FinishedTitlesSummary.unitsOf(manga), 120);
  });

  test('counts the days only between two whole dates', () {
    const start = FuzzyDate(year: 2026, month: 3, day: 2);
    int? days(FuzzyDate from, FuzzyDate to, {int units = 28}) =>
        FinishedTitlesSummary.daysOf(done(from: from, to: to, units: units));
    expect(days(start, const FuzzyDate(year: 2026, month: 3, day: 20)), 18);
    expect(days(start, start), 1);
    expect(days(start, start, units: 1), isNull);
    expect(days(start, const FuzzyDate(year: 2026, month: 3)), isNull);
    expect(days(start, const FuzzyDate(year: 2025, month: 3, day: 1)), isNull);
    expect(days(FuzzyDate.empty, start), isNull);
  });
}
