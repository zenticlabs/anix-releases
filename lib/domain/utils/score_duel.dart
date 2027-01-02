import 'dart:math';

import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/score_steps.dart';

enum DuelAnswer {
  /// The title being scored was liked more.
  better,
  same,
  worse,
}

/// Where a title ended up among the viewer's others: next to [below] and
/// [above], each null at that end of the list. The same one on both sides when
/// they were liked the same.
typedef DuelResult = ({
  double score,
  MediaListEntry? below,
  MediaListEntry? above,
});

/// Finds a title's score by setting it against others the viewer has scored,
/// one for each mark, halving what is left at each answer.
class ScoreDuel {
  ScoreDuel(ScorePeers peers, {Random? random})
    : _steps = peers.steps,
      _rivals = _draw(peers, random ?? Random());

  /// Fewer different scores than this would say nothing.
  static const int minRivals = 3;

  static bool canPlay(ScorePeers peers) => peers.byMark.length >= minRivals;

  static List<MediaListEntry> _draw(ScorePeers peers, Random random) => [
    for (final mark in peers.byMark.keys.toList()..sort())
      peers.byMark[mark]![random.nextInt(peers.byMark[mark]!.length)],
  ];

  final ScoreSteps _steps;

  /// From the lowest score to the highest.
  final List<MediaListEntry> _rivals;

  /// The title is over the first and under the second.
  int _low = -1;
  late int _high = _rivals.length;
  MediaListEntry? _equal;

  /// Who comes next; null once there is a [result].
  MediaListEntry? get rival =>
      _equal != null || _high - _low <= 1 ? null : _rivals[(_low + _high) >> 1];

  void answer(DuelAnswer answer) {
    final middle = (_low + _high) >> 1;
    switch (answer) {
      case DuelAnswer.better:
        _low = middle;
      case DuelAnswer.worse:
        _high = middle;
      case DuelAnswer.same:
        _equal = rival;
    }
  }

  DuelResult? get result {
    if (rival != null) return null;
    if (_equal case final equal?) {
      return (score: equal.score, below: equal, above: equal);
    }
    final below = _low < 0 ? null : _rivals[_low];
    final above = _high >= _rivals.length ? null : _rivals[_high];
    return (score: _between(below, above), below: below, above: above);
  }

  double _between(MediaListEntry? below, MediaListEntry? above) {
    final step = _steps.step;
    if (below == null) {
      // A whole point under the lowest.
      return _steps.tidy(max(step, above!.score - max(1, step)));
    }
    if (above == null) return _steps.tidy(below.score + step);
    final middle = (below.score + above.score) / 2;
    return max(below.score, (middle / step).floor() * step);
  }
}
