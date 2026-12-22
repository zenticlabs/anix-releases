import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/watching_now_order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 16, 18);
  FollowingMediaGroup group(int id, {required int hoursAgo}) =>
      FollowingMediaGroup(
        media: Media(
          id: id,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'Title $id'),
        ),
        entries: const [],
        latestUpdatedAt:
            now.subtract(Duration(hours: hoursAgo)).millisecondsSinceEpoch ~/
            1000,
      );
  List<int> ids(List<FollowingMediaGroup> groups) => [
    for (final g in groups) g.media.id,
  ];
  List<int> all(WatchingNowRow row) =>
      ids([...row.news, ...row.rest, ...row.stale]);

  test('updates of the week not seen yet go first, newest in front', () {
    final row = orderWatchingNow([
      group(1, hoursAgo: 24 * 6),
      group(2, hoursAgo: 24 * 8),
      group(3, hoursAgo: 1),
    ], now: now);
    expect(ids(row.news), [3, 1]);
    expect(ids(row.rest), [2]);
  });

  test('an update goes in front once; a later one of it again', () {
    final ichi = group(1, hoursAgo: 21);
    final other = group(2, hoursAgo: 30);
    final seen = {watchingUpdateKey(ichi), watchingUpdateKey(other)};

    final row = orderWatchingNow([ichi, other], now: now, seen: seen);
    expect(row.news, isEmpty);
    expect(ids(row.rest), unorderedEquals([1, 2]));

    final nextChapter = group(1, hoursAgo: 2);
    final later = orderWatchingNow([nextChapter, other], now: now, seen: seen);
    expect(ids(later.news), [1]);
  });

  test('the rest takes turns: each visit moves the front title last', () {
    final groups = [
      for (var id = 1; id < 5; id++) group(id, hoursAgo: 24 * 10),
    ];
    var rotation = <int>[2, 4, 1, 3];
    final fronts = <int>[];
    for (var visit = 0; visit < 4; visit++) {
      final row = orderWatchingNow(groups, now: now, rotation: rotation);
      fronts.add(row.rest.first.media.id);
      rotation = nextWatchingRotation(row);
    }
    expect(fronts, [2, 4, 1, 3]);
  });

  test('titles new to the row join the turn in front, newest first', () {
    final row = orderWatchingNow(
      [
        group(1, hoursAgo: 24 * 10),
        group(2, hoursAgo: 24 * 9),
        group(3, hoursAgo: 24 * 12),
      ],
      now: now,
      rotation: [1],
    );
    expect(ids(row.rest), [2, 3, 1]);
  });

  test('what nobody touched in three months goes last', () {
    final row = orderWatchingNow([
      group(1, hoursAgo: 24 * 400),
      group(2, hoursAgo: 24 * 100),
      group(3, hoursAgo: 24 * 80),
    ], now: now);
    expect(all(row), [3, 2, 1]);
  });

  test('previous titles keep their order, new ones last, news first', () {
    final row = orderWatchingNow(
      [
        for (var id = 1; id < 6; id++) group(id, hoursAgo: 24 * 10),
        group(9, hoursAgo: 1),
      ],
      now: now,
      previous: [4, 2, 5, 1],
    );
    expect(all(row), [9, 4, 2, 5, 1, 3]);
  });
}
