import 'package:anix/domain/models/feed_models.dart';

/// How long a friend's update not seen yet goes in front of the row.
const Duration watchingNewsAge = Duration(days: 7);

/// Untouched for longer, a title is likely forgotten, not being watched.
const Duration watchingStaleAge = Duration(days: 90);

/// One friend's update of a title: it goes in front once, a later update
/// of the same title again.
String watchingUpdateKey(FollowingMediaGroup group) =>
    '${group.media.id}:${group.latestUpdatedAt}';

/// The "watching now" row, in three parts.
typedef WatchingNowRow = ({
  /// Updates of the last [watchingNewsAge] not [seen] yet, newest first.
  List<FollowingMediaGroup> news,

  /// The others, in turn: each visit moves the front one to the back.
  List<FollowingMediaGroup> rest,

  /// What nobody touched in [watchingStaleAge], newest first.
  List<FollowingMediaGroup> stale,
});

/// Orders the "watching now" row so it doesn't always open on the same title.
///
/// [seen] holds the [watchingUpdateKey]s already shown in front. [rotation]
/// is the turn of the rest (media ids): titles not in it yet go first,
/// newest first. [previous] (media ids) keeps the order on screen instead,
/// when fresh data takes over from saved data (titles new to it go last).
WatchingNowRow orderWatchingNow(
  List<FollowingMediaGroup> groups, {
  required DateTime now,
  Set<String> seen = const {},
  List<int> rotation = const [],
  List<int> previous = const [],
}) {
  int secondsAt(Duration age) =>
      now.subtract(age).millisecondsSinceEpoch ~/ 1000;
  int newestFirst(FollowingMediaGroup a, FollowingMediaGroup b) =>
      b.latestUpdatedAt.compareTo(a.latestUpdatedAt);
  final newsSince = secondsAt(watchingNewsAge);
  final staleSince = secondsAt(watchingStaleAge);

  final news = <FollowingMediaGroup>[];
  final rest = <FollowingMediaGroup>[];
  final stale = <FollowingMediaGroup>[];
  for (final group in groups) {
    if (group.latestUpdatedAt < staleSince) {
      stale.add(group);
    } else if (group.latestUpdatedAt >= newsSince &&
        !seen.contains(watchingUpdateKey(group))) {
      news.add(group);
    } else {
      rest.add(group);
    }
  }
  news.sort(newestFirst);
  stale.sort(newestFirst);

  // Titles new to the row join the turn in front; new to the screen, last.
  final keepScreen = previous.isNotEmpty;
  final turn = keepScreen ? previous : rotation;
  int placeOf(FollowingMediaGroup group) => turn.indexOf(group.media.id);
  rest.sort((a, b) {
    final pa = placeOf(a);
    final pb = placeOf(b);
    if (pa < 0 && pb < 0) return newestFirst(a, b);
    if (pa < 0 || pb < 0) return (pa < 0) == keepScreen ? 1 : -1;
    return pa.compareTo(pb);
  });
  return (news: news, rest: rest, stale: stale);
}

/// The turn after a visit that showed [row]: the rest's front title goes
/// last, and the news, which just had their turn in front, after it.
List<int> nextWatchingRotation(WatchingNowRow row) {
  final rest = [for (final group in row.rest) group.media.id];
  return [
    ...rest.skip(1),
    ...rest.take(1),
    for (final group in row.news) group.media.id,
  ];
}
