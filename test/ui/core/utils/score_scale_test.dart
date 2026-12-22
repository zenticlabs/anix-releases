import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => ScoreScale.set('POINT_10_DECIMAL'));

  test('writes AniList 0-100 scores in the account system', () {
    expect(ScoreScale.text(84), '8.4');
    expect(ScoreScale.denominator, '/10');
    ScoreScale.set('POINT_100');
    expect(ScoreScale.text(84.4), '84');
    expect(ScoreScale.denominator, '/100');
    ScoreScale.set('POINT_5');
    expect(ScoreScale.text(84), '4.2');
    expect(ScoreScale.denominator, '/5');
    ScoreScale.set('POINT_3');
    expect(ScoreScale.text(50), '1.5');
    ScoreScale.set('');
    expect(ScoreScale.format, 'POINT_3');
  });
}
