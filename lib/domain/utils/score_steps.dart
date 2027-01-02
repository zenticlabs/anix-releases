import 'package:anix/domain/models/media_list_entry.dart';

/// The marks a score stops at when it is given by hand, in the AniList scoring
/// system [format]: every half point of ten, every five of a hundred.
class ScoreSteps {
  const ScoreSteps(this.format);

  final String format;

  double get max => switch (format) {
    'POINT_100' => 100,
    'POINT_5' => 5,
    'POINT_3' => 3,
    _ => 10,
  };

  double get step => switch (format) {
    'POINT_100' => 5,
    'POINT_10_DECIMAL' => 0.5,
    _ => 1,
  };

  /// The last mark; the first, 0, is no score.
  int get last => (max / step).round();

  double scoreAt(int mark) => mark * step;

  /// The mark closest to [score]; never "no score" for one that was given.
  int markOf(double score) =>
      score <= 0 ? 0 : (score / step).round().clamp(1, last);

  /// [score] inside the scale, with what the system keeps after the point.
  double tidy(double score) {
    final inside = score.clamp(0.0, max);
    return format == 'POINT_10_DECIMAL'
        ? (inside * 10).round() / 10
        : inside.roundToDouble();
  }
}

/// The viewer's other scored titles, by the mark of their score.
class ScorePeers {
  ScorePeers(Iterable<MediaListEntry> entries, this.steps)
    : _scored = [
        for (final entry in entries)
          if (entry.score > 0) entry,
      ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)) {
    for (final entry in _scored) {
      (byMark[steps.markOf(entry.score)] ??= []).add(entry);
    }
  }

  final ScoreSteps steps;
  final List<MediaListEntry> _scored;

  /// The last changed first.
  final Map<int, List<MediaListEntry>> byMark = {};

  bool get isEmpty => _scored.isEmpty;

  List<MediaListEntry> withScore(double score) => [
    for (final entry in _scored)
      if (entry.score == score) entry,
  ];
}
