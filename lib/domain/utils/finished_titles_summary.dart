import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';

/// How much finished titles took, and what the viewer thought of them.
abstract final class FinishedTitlesSummary {
  /// The mean of the scores given, in the user's own system; 0 with none.
  static double meanOf(Iterable<MediaListEntry> entries) {
    var scored = 0;
    var scores = 0.0;
    for (final entry in entries) {
      if (entry.score <= 0) continue;
      scored++;
      scores += entry.score;
    }
    return scored == 0 ? 0 : scores / scored;
  }

  /// The episodes or chapters of a finished title.
  static int unitsOf(MediaListEntry entry) =>
      entry.media.totalUnits ?? entry.progress;

  /// How long it takes to watch, or null when that is unknown.
  static int? minutesOf(MediaListEntry entry) {
    final duration = entry.media.duration ?? 0;
    final minutes = duration * unitsOf(entry);
    return entry.media.type == MediaType.manga || minutes <= 0 ? null : minutes;
  }

  /// How many days it took, one at least; null for a single episode, which
  /// takes none, and without both whole dates.
  static int? daysOf(MediaListEntry entry) {
    final start = entry.startedAt, end = entry.completedAt;
    if (unitsOf(entry) < 2 ||
        start.isEmpty ||
        end.isEmpty ||
        start.day == null ||
        end.day == null) {
      return null;
    }
    final days = DateTime.utc(end.year!, end.month ?? 1, end.day!)
        .difference(DateTime.utc(start.year!, start.month ?? 1, start.day!))
        .inDays;
    return days < 0
        ? null
        : days == 0
        ? 1
        : days;
  }
}
