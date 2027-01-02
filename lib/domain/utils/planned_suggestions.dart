import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';

/// Orders the planned titles that can be started now by how good a pick each
/// is today, best first. Uses only the list itself (no request):
///
/// - taste: genres of the titles the user rated above their own average count
///   for, below it (or dropped) against;
/// - ease: short series and well-liked ones on AniList go first;
/// - waiting: what has sat longest in the planned list rises a little;
/// - the day: a small nudge that changes daily, so the order rotates and every
///   title comes up sooner or later, while staying the same all day. Without
///   [daily] (a list people look things up in) the order holds still.
abstract final class PlannedSuggestions {
  static List<MediaListEntry> rank(
    List<MediaListEntry> allEntries, {
    required DateTime now,
    bool daily = true,
  }) {
    final planned = MediaListQuery.startable(allEntries);
    if (planned.length < 2) return planned;
    final taste = genreTaste(allEntries);
    // The local calendar day, so the order turns over at midnight.
    final day =
        DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    final nowSeconds = now.millisecondsSinceEpoch ~/ 1000;
    final scores = {
      for (final entry in planned)
        entry.id: score(
          entry,
          taste: taste,
          nowSeconds: nowSeconds,
          day: day,
          daily: daily,
        ),
    };
    return planned..sort((a, b) => scores[b.id]!.compareTo(scores[a.id]!));
  }

  /// The same measure over every title that can be started or continued now,
  /// for the lists that aren't only of planned ones: there what counts as
  /// short is what is left, and what was left alone longest rises.
  static List<MediaListEntry> rankOpen(
    List<MediaListEntry> allEntries, {
    required DateTime now,
  }) {
    final open = [
      for (final entry in allEntries)
        if (entry.canStep ||
            (entry.status == MediaListStatus.planning &&
                entry.media.isReleased))
          entry,
    ];
    final taste = genreTaste(allEntries);
    final nowSeconds = now.millisecondsSinceEpoch ~/ 1000;
    final scores = {
      for (final entry in open)
        entry.id: score(
          entry,
          taste: taste,
          nowSeconds: nowSeconds,
          day: 0,
          daily: false,
        ),
    };
    return open..sort((a, b) => scores[b.id]!.compareTo(scores[a.id]!));
  }

  /// How a title fits today; higher is better.
  static double score(
    MediaListEntry entry, {
    required Map<String, double> taste,
    required int nowSeconds,
    required int day,
    bool daily = true,
  }) {
    final media = entry.media;
    final known = [for (final genre in media.genres) ?taste[genre]];
    final fit = known.isEmpty
        ? 0.0
        : known.reduce((a, b) => a + b) / known.length;
    final episodes = media.episodes;
    final left = episodes == null || entry.status == MediaListStatus.planning
        ? episodes
        : episodes - entry.progress;
    final ease = switch (left) {
      null => 0.0,
      <= 13 => 0.3,
      <= 26 => 0.15,
      > 60 => -0.2,
      _ => 0.0,
    };
    final community = media.averageScore == null
        ? 0.0
        : (media.averageScore! - 70) / 30 * 0.4;
    final waitedYears = entry.updatedAt <= 0
        ? 0.0
        : ((nowSeconds - entry.updatedAt) / (365 * 86400)).clamp(0.0, 1.0);
    return fit +
        ease +
        community +
        waitedYears * 0.3 +
        (daily ? _nudge(entry, day) : 0);
  }

  /// Per genre, how much more (positive) or less the user liked its titles
  /// than their average: roughly −1 to 1. Dropped titles count against.
  static Map<String, double> genreTaste(List<MediaListEntry> allEntries) {
    final rated = [
      for (final entry in allEntries)
        if (entry.score > 0 && entry.status != MediaListStatus.planning) entry,
    ];
    // Scores come in the user's own format: 10 points or 100.
    final scale = rated.any((e) => e.score > 10) ? 1.0 : 10.0;
    final average = rated.isEmpty
        ? 0.0
        : rated.map((e) => e.score * scale).reduce((a, b) => a + b) /
              rated.length;
    final sums = <String, double>{};
    final counts = <String, int>{};
    void add(MediaListEntry entry, double weight) {
      for (final genre in entry.media.genres) {
        sums[genre] = (sums[genre] ?? 0) + weight;
        counts[genre] = (counts[genre] ?? 0) + 1;
      }
    }

    for (final entry in rated) {
      add(entry, ((entry.score * scale - average) / 50).clamp(-1.0, 1.0));
    }
    for (final entry in allEntries) {
      if (entry.status == MediaListStatus.dropped && entry.score == 0) {
        add(entry, -0.6);
      }
    }
    return {
      for (final genre in sums.keys) genre: sums[genre]! / counts[genre]!,
    };
  }

  /// 0 to 0.5, fixed for one title on one day.
  static double _nudge(MediaListEntry entry, int day) {
    final hash = (entry.mediaId * 2654435761 + day * 40503) & 0xffff;
    return hash / 0xffff * 0.5;
  }
}
