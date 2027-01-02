import 'package:anix/domain/utils/score_duel.dart';
import 'package:anix/domain/utils/score_steps.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_entries.dart';

ScorePeers _peers(List<double> scores, [String format = 'POINT_10_DECIMAL']) =>
    ScorePeers([
      for (final (i, score) in scores.indexed)
        sampleEntry(id: i + 1).copyWith(score: score),
    ], ScoreSteps(format));

/// Plays as someone who likes the title as much as [taste].
({double score, int questions}) _play(ScorePeers peers, double taste) {
  final duel = ScoreDuel(peers);
  var questions = 0;
  for (var rival = duel.rival; rival != null; rival = duel.rival) {
    questions++;
    duel.answer(
      taste == rival.score
          ? DuelAnswer.same
          : taste > rival.score
          ? DuelAnswer.better
          : DuelAnswer.worse,
    );
  }
  return (score: duel.result!.score, questions: questions);
}

void main() {
  test('needs three different scores', () {
    expect(ScoreDuel.canPlay(_peers([8, 8, 9])), isFalse);
    expect(ScoreDuel.canPlay(_peers([7, 8, 9])), isTrue);
  });

  test('lands between two titles, or a step past the ends', () {
    final peers = _peers([5, 7, 9]);
    expect(_play(peers, 8).score, 8);
    expect(_play(peers, 6).score, 6);
    expect(_play(peers, 7).score, 7);
    expect(_play(peers, 10).score, 9.5);
    expect(_play(peers, 1).score, 4);
    expect(_play(_peers([1, 9, 10]), 11).score, 10);
    expect(_play(_peers([0.5, 9, 10]), 0).score, 0.5);
  });

  test('never leaves the gap between two close scores', () {
    expect(_play(_peers([5, 8.2, 8.3]), 8.25).score, 8.2);
    final result = _play(_peers([60, 72, 78], 'POINT_100'), 75);
    expect(result.score, 75);
  });

  test('takes at most five questions however long the list is', () {
    final peers = _peers([for (var i = 5; i <= 100; i++) i / 10]);
    for (var taste = 0.0; taste < 11; taste += 0.25) {
      expect(_play(peers, taste).questions, lessThanOrEqualTo(5));
    }
  });
}
