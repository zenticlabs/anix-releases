import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/recommendation_anchor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_entries.dart';

void main() {
  final day = DateTime(2026, 12, 18);

  Set<int> picksOver(
    List<MediaListEntry> entries,
    int days, {
    String? scoreFormat,
  }) => {
    for (var i = 0; i < days; i++)
      pickRecommendationAnchor(
        entries,
        day.add(Duration(days: i)),
        scoreFormat: scoreFormat,
      )!.id,
  };

  test('nothing finished gives no anchor', () {
    final entries = [
      sampleEntry(id: 1),
      sampleEntry(id: 2, status: MediaListStatus.planning),
    ];
    expect(pickRecommendationAnchor(entries, day), isNull);
  });

  test('never an adult title', () {
    const entry = MediaListEntry(
      id: 1,
      mediaId: 1,
      status: MediaListStatus.completed,
      score: 10,
      progress: 1,
      media: Media(
        id: 1,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'A'),
        isAdult: true,
      ),
    );
    expect(pickRecommendationAnchor([entry], day), isNull);
  });

  test('takes turns among finished titles scored at or above average', () {
    // Average of 10, 9, 8 and 3 is 7.5.
    final entries = [
      sampleEntry(id: 1, status: MediaListStatus.completed, score: 10),
      sampleEntry(id: 2, status: MediaListStatus.repeating, score: 9),
      sampleEntry(id: 3, status: MediaListStatus.completed, score: 8),
      sampleEntry(id: 4, status: MediaListStatus.completed, score: 3),
      sampleEntry(id: 5, score: 10),
    ];
    expect(picksOver(entries, 3), {501, 502, 503});
  });

  test('good scores (8 of 10) come first, whatever the average', () {
    final entries = [
      sampleEntry(id: 1, status: MediaListStatus.completed, score: 10),
      sampleEntry(id: 2, status: MediaListStatus.completed, score: 8),
      sampleEntry(id: 3, status: MediaListStatus.completed, score: 7.5),
      sampleEntry(id: 4, status: MediaListStatus.completed, score: 7),
    ];
    expect(picksOver(entries, 6, scoreFormat: 'POINT_10_DECIMAL'), {501, 502});
  });

  test('good follows the scale: 4 of 5 stars, 80 of 100, the happy face', () {
    List<MediaListEntry> of(List<double> scores) => [
      for (var i = 0; i < scores.length; i++)
        sampleEntry(
          id: i + 1,
          status: MediaListStatus.completed,
          score: scores[i],
        ),
    ];
    expect(picksOver(of([5, 4, 3]), 6, scoreFormat: 'POINT_5'), {501, 502});
    expect(picksOver(of([85, 80, 79]), 6, scoreFormat: 'POINT_100'), {
      501,
      502,
    });
    expect(picksOver(of([3, 2, 2]), 6, scoreFormat: 'POINT_3'), {501});
  });

  test('a harsh scorer with no good score gets the above-average ones', () {
    final entries = [
      sampleEntry(id: 1, status: MediaListStatus.completed, score: 7),
      sampleEntry(id: 2, status: MediaListStatus.completed, score: 6),
      sampleEntry(id: 3, status: MediaListStatus.completed, score: 3),
    ];
    expect(picksOver(entries, 6, scoreFormat: 'POINT_10'), {501, 502});
  });

  test('many top scores all get their turn', () {
    final entries = [
      for (var i = 1; i <= 30; i++)
        sampleEntry(id: i, status: MediaListStatus.completed, score: 10),
      sampleEntry(id: 40, status: MediaListStatus.completed, score: 5),
    ];
    expect(picksOver(entries, 30).length, 30);
  });

  test('the same day gives the same anchor; the next day another', () {
    final entries = [
      sampleEntry(id: 1, status: MediaListStatus.completed, score: 10),
      sampleEntry(id: 2, status: MediaListStatus.completed, score: 10),
    ];
    final today = pickRecommendationAnchor(entries, day)!.id;
    expect(pickRecommendationAnchor(entries, day)!.id, today);
    expect(
      pickRecommendationAnchor(entries, day.add(const Duration(days: 1)))!.id,
      isNot(today),
    );
  });

  test('without scores, uses finished titles anyway', () {
    final entries = [
      sampleEntry(id: 1, status: MediaListStatus.completed, score: 0),
    ];
    expect(pickRecommendationAnchor(entries, day)!.id, 501);
  });
}
