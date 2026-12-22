import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';

/// A score the user calls good, out of 100: 8 of 10, 4 of 5 stars, the
/// happy face of 3.
const double goodScore = 80;

/// The title Explore's "Because you liked …" row starts from: one of the
/// finished titles (completed or rewatching) the user scored good in their
/// [scoreFormat], a different one each [day], in turn. A harsh scorer with
/// no good score gets those at or above their own average; without scores,
/// any finished title; null when nothing is finished. Never an adult one:
/// Explore would show its name.
Media? pickRecommendationAnchor(
  List<MediaListEntry> entries,
  DateTime day, {
  String? scoreFormat,
}) {
  final finished = [
    for (final entry in entries)
      if (!entry.media.isAdult &&
          (entry.status == MediaListStatus.completed ||
              entry.status == MediaListStatus.repeating))
        entry,
  ];
  if (finished.isEmpty) return null;
  final scored = finished.where((e) => e.score > 0).toList();
  final List<MediaListEntry> picks;
  if (scored.isEmpty) {
    picks = finished;
  } else {
    final good = scoreFormat == null
        ? const <MediaListEntry>[]
        : [
            for (final e in scored)
              if (DuoComparison.normalizeScore(e.score, scoreFormat) >=
                  goodScore)
                e,
          ];
    if (good.isNotEmpty) {
      picks = good;
    } else {
      // The average in the user's own scale works with any format.
      final average =
          scored.fold<double>(0, (sum, e) => sum + e.score) / scored.length;
      picks = scored.where((e) => e.score >= average).toList();
    }
  }
  // A steady order, so each day moves to the next title.
  picks.sort((a, b) => a.mediaId.compareTo(b.mediaId));
  final dayNumber = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2000)).inDays;
  return picks[dayNumber % picks.length].media;
}
