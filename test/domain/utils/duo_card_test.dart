import 'package:anix/domain/utils/duo_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/duo_samples.dart';

void main() {
  List<int> ids(DuoCard card) => [for (final p in card.picks) p.media.id];

  test('shows the four titles both love most and the widest fight', () {
    final card = DuoCard.of(
      duoComparison([
        duoItem(1, 8, 8),
        duoItem(2, 10, 9),
        duoItem(3, 9, 9),
        duoItem(4, 8, 10),
        duoItem(5, 8, 9),
        duoItem(6, 10, 4),
        duoItem(7, 3, 6),
      ]),
    );
    expect(card.picksKind, DuoCardPicks.loved);
    // Between equal sums, the one they agree on goes first.
    expect(ids(card), [2, 3, 4, 5]);
    expect(card.fight?.media.id, 6);
  });

  test('without a title both love, shows one they agree on', () {
    final card = DuoCard.of(
      duoComparison([duoItem(1, 6, 7), duoItem(2, 5, 5), duoItem(3, 9, 7.5)]),
    );
    expect(card.picksKind, DuoCardPicks.agreed);
    expect(ids(card), [1]);
    expect(card.fight, isNull);
  });

  test('without scores, shows what is on both lists', () {
    final card = DuoCard.of(
      duoComparison([duoItem(1, 0, 9), duoItem(2, 0, 0)]),
    );
    expect(card.picksKind, DuoCardPicks.shared);
    expect(ids(card), [1, 2]);
  });

  test('adult titles and private entries never get in', () {
    final card = DuoCard.of(
      duoComparison([
        duoItem(1, 10, 10, isAdult: true),
        duoItem(2, 10, 1, isAdult: true),
        duoItem(3, 10, 10, isPrivate: true),
        duoItem(4, 10, 1, isPrivate: true),
      ]),
    );
    expect(card.picks, isEmpty);
    expect(card.fight, isNull);
  });

  test('every percentage has a tier', () {
    expect(DuoAffinityTier.of(100), DuoAffinityTier.soulmates);
    expect(DuoAffinityTier.of(87), DuoAffinityTier.nearlySame);
    expect(DuoAffinityTier.of(60), DuoAffinityTier.goodMatch);
    expect(DuoAffinityTier.of(40), DuoAffinityTier.halfway);
    expect(DuoAffinityTier.of(0), DuoAffinityTier.apart);
  });
}
