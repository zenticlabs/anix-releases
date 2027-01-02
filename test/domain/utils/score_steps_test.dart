import 'package:anix/domain/utils/score_steps.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_entries.dart';

void main() {
  test('every scoring system has its own marks', () {
    int marks(String format) => ScoreSteps(format).last;
    expect(marks('POINT_10_DECIMAL'), 20);
    expect(marks('POINT_100'), 20);
    expect(marks('POINT_10'), 10);
    expect(marks('POINT_5'), 5);
    expect(marks('POINT_3'), 3);
  });

  test('a score keeps its value and takes the closest mark', () {
    const steps = ScoreSteps('POINT_10_DECIMAL');
    expect(steps.markOf(8.3), 17);
    expect(steps.markOf(0.1), 1);
    expect(steps.markOf(0), 0);
    expect(steps.tidy(8.34), 8.3);
    expect(steps.tidy(12), 10);
    expect(const ScoreSteps('POINT_10').tidy(7.6), 8);
  });

  test('titles are found by their score, the last changed first', () {
    final peers = ScorePeers([
      sampleEntry(id: 1).copyWith(score: 8, updatedAt: 1),
      sampleEntry(id: 2).copyWith(score: 8, updatedAt: 5),
      sampleEntry(id: 3).copyWith(score: 8.2),
      sampleEntry(id: 4).copyWith(score: 0),
    ], const ScoreSteps('POINT_10_DECIMAL'));
    expect([for (final e in peers.withScore(8)) e.id], [2, 1]);
    expect([for (final e in peers.byMark[16]!) e.id], [2, 1, 3]);
    expect(peers.byMark.containsKey(0), isFalse);
  });
}
