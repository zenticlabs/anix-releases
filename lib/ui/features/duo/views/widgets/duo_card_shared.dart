import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/duo_card.dart';
import 'package:anix/domain/utils/duo_stats.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/share_card_parts.dart';
import 'package:flutter/material.dart';

/// The shared image, in pixels; every size on the cards is in these.
const Size duoCardSize = Size(1080, 1350);

/// Every picture the cards of [card] draw, to load before one is turned
/// into an image.
List<ImageProvider> duoCardPictures(DuoCard card) => [
  ...shareCardPictures([
    card.comparison.me.avatarUrl,
    card.comparison.friend.avatarUrl,
    for (final pick in card.picks) pick.media.bestCover,
    card.fight?.media.bestCover,
  ]),
  for (final name in ['suri_match', 'suri_apart', 'icon_sun', 'icon_ink'])
    shareCardAsset(name),
];

/// The words of a card, in the app's language.
extension DuoCardTexts on DuoCard {
  String headline(AppLocalizations l10n) => switch (tier) {
    DuoAffinityTier.soulmates => l10n.duoTierSoulmates,
    DuoAffinityTier.nearlySame => l10n.duoTierNearlySame,
    DuoAffinityTier.goodMatch => l10n.duoTierGoodMatch,
    DuoAffinityTier.halfway => l10n.duoTierHalfway,
    DuoAffinityTier.apart =>
      _type == MediaType.manga
          ? l10n.duoTierApartManga
          : l10n.duoTierApartAnime,
  };

  MediaType? get _type => [
    ...comparison.shared.map((item) => item.media),
    ...comparison.onlyFriend.map((entry) => entry.media),
    ...comparison.onlyMe.map((entry) => entry.media),
  ].firstOrNull?.type;

  String picksLabel(AppLocalizations l10n) => picks.isEmpty
      ? l10n.duoNoSharedTitle
      : switch (picksKind) {
          DuoCardPicks.loved => l10n.duoCardLoved,
          DuoCardPicks.agreed => l10n.duoCardAgreed,
          DuoCardPicks.shared => l10n.duoCardShared,
        };

  String fightGave(AppLocalizations l10n, DuoScoredTitle fight) =>
      l10n.duoCardGave(
        _short(comparison.me.name),
        shareCardScore(fight.mine),
        _short(comparison.friend.name),
        shareCardScore(fight.friend),
      );

  /// Both scores have to fit next to the names.
  static String _short(String name) =>
      name.length <= 11 ? name : '${name.substring(0, 10)}…';
}

/// What both gave a title; null when one of them did not score it.
String? duoCardBothScores(AppLocalizations l10n, DuoScoredTitle title) {
  if (title.mine <= 0 || title.friend <= 0) return null;
  final mine = shareCardScore(title.mine);
  final friend = shareCardScore(title.friend);
  return mine == friend
      ? l10n.duoCardSameScore(mine)
      : l10n.duoCardScores(mine, friend);
}

/// The affinity, its sign at half the size.
class DuoCardPercent extends StatelessWidget {
  const DuoCardPercent({
    super.key,
    required this.percent,
    required this.size,
    this.color = AppTheme.brandInk,
  });

  final int percent;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: '$percent',
      children: [
        TextSpan(
          text: '%',
          style: TextStyle(fontSize: size / 2, letterSpacing: size * -0.015),
        ),
      ],
    ),
    maxLines: 1,
    softWrap: false,
    style: shareCardFigure(size, color: color),
  );
}
