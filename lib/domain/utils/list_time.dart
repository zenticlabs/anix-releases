import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';

/// How long the titles of a list take, from what the list already knows.
abstract final class ListTime {
  /// Episodes or chapters left. A title without a known end counts only what
  /// is out.
  static int unitsLeft(MediaListEntry entry) {
    final known = entry.media.totalUnits ?? entry.media.airedEpisodes ?? 0;
    final left = known - entry.progress;
    return left < 0 ? 0 : left;
  }

  static int hoursLeft(Iterable<MediaListEntry> entries) =>
      _hours(entries, unitsLeft);

  static int hoursSeen(Iterable<MediaListEntry> entries) =>
      _hours(entries, (entry) => entry.progress);

  /// Whole hours; anything above nothing is at least one.
  static int _hours(
    Iterable<MediaListEntry> entries,
    int Function(MediaListEntry entry) units,
  ) {
    var minutes = 0;
    for (final entry in entries) {
      if (entry.media.type != MediaType.anime) continue;
      minutes += units(entry) * (entry.media.duration ?? 0);
    }
    if (minutes <= 0) return 0;
    final hours = (minutes / 60).round();
    return hours == 0 ? 1 : hours;
  }
}
