import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/utils/duo_stats.dart';

/// How well two people match, in words.
enum DuoAffinityTier {
  soulmates(90),
  nearlySame(75),
  goodMatch(60),
  halfway(40),
  apart(0);

  const DuoAffinityTier(this.from);

  /// The lowest affinity percentage of the tier.
  final int from;

  static DuoAffinityTier of(int percent) =>
      values.firstWhere((tier) => percent >= tier.from, orElse: () => apart);
}

/// What the titles in front of the card have in common.
enum DuoCardPicks {
  /// Both scored them high.
  loved,

  /// Nothing both love, but one title they scored alike.
  agreed,

  /// No good score to go by: they are on both lists.
  shared,
}

/// What the image that shares a comparison shows, derived from a
/// [DuoComparison] that is already loaded. The image leaves the app, so
/// adult titles and the viewer's private entries never get in.
class DuoCard {
  const DuoCard({
    required this.comparison,
    required this.tier,
    required this.picksKind,
    required this.picks,
    required this.fight,
  });

  factory DuoCard.of(DuoComparison comparison) {
    final titles = <DuoScoredTitle>[
      for (final item in comparison.shared)
        if (!item.media.isAdult &&
            !item.myEntry.isPrivate &&
            !item.friendEntry.isPrivate)
          (
            media: item.media,
            mine: comparison.scoresOf(item).mine,
            friend: comparison.scoresOf(item).friend,
          ),
    ];
    final scored = titles.where((t) => t.mine > 0 && t.friend > 0).toList();

    // Best scored first; between equals, the one they agree on.
    final best = [...scored]
      ..sort((a, b) {
        final bySum = (b.mine + b.friend).compareTo(a.mine + a.friend);
        return bySum != 0 ? bySum : _gap(a).compareTo(_gap(b));
      });
    final loved = best
        .where((t) => t.mine >= _lovedFrom && t.friend >= _lovedFrom)
        .take(_maxPicks)
        .toList();
    final agreed = best.where((t) => _gap(t) <= 1).take(1).toList();

    final fights = scored.where((t) => _gap(t) >= _fightFrom).toList()
      ..sort((a, b) => _gap(b).compareTo(_gap(a)));

    final (kind, picks) = loved.isNotEmpty
        ? (DuoCardPicks.loved, loved)
        : agreed.isNotEmpty
        ? (DuoCardPicks.agreed, agreed)
        : (DuoCardPicks.shared, titles.take(_maxPicks).toList());
    return DuoCard(
      comparison: comparison,
      tier: DuoAffinityTier.of(comparison.compatibilityPercent),
      picksKind: kind,
      picks: picks,
      fight: fights.firstOrNull,
    );
  }

  static const double _lovedFrom = 8;
  static const double _fightFrom = 2;
  static const int _maxPicks = 4;

  static double _gap(DuoScoredTitle t) => (t.mine - t.friend).abs();

  final DuoComparison comparison;
  final DuoAffinityTier tier;
  final DuoCardPicks picksKind;

  /// Up to four; empty when the two lists share nothing.
  final List<DuoScoredTitle> picks;

  /// The title they disagree most about, two points or more.
  final DuoScoredTitle? fight;

  int get percent => comparison.compatibilityPercent;

  /// Whether Suri celebrates or shrugs.
  bool get isMatch => percent >= 50;
}
