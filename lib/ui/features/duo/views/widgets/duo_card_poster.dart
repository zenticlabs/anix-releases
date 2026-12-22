import 'package:anix/domain/models/duo_card_style.dart';
import 'package:anix/domain/utils/duo_card.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/share_card_parts.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_card_shared.dart';
import 'package:flutter/material.dart';

/// The poster: the affinity on yellow, what both love on blue and their
/// biggest disagreement on ink. [style] says what stands next to the number.
class DuoCardPoster extends StatelessWidget {
  const DuoCardPoster({super.key, required this.card, required this.style});

  final DuoCard card;
  final DuoCardStyle style;

  static const double _left = 70;
  static const double _bandTop = 770;
  static const double _footerTop = 1170;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final me = card.comparison.me;
    final friend = card.comparison.friend;
    // Without a title there is no cover to build it around.
    final look = style == DuoCardStyle.cover && card.picks.isEmpty
        ? DuoCardStyle.faces
        : style;
    final isWide = card.percent >= 100;
    final numberSize = switch (look) {
      DuoCardStyle.suri => isWide ? 258.0 : 356.0,
      DuoCardStyle.faces => isWide ? 258.0 : 356.0,
      _ => isWide ? 240.0 : 330.0,
    };
    final headlineWidth = switch (look) {
      DuoCardStyle.suri => 580.0,
      DuoCardStyle.faces => 650.0,
      _ => 505.0,
    };
    final namesLeft = look == DuoCardStyle.faces ? _left : 376.0;

    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: AppTheme.brandSun)),
        const Positioned(
          left: 0,
          right: 0,
          top: _bandTop,
          height: _footerTop - _bandTop,
          child: ColoredBox(color: AppTheme.brandSky),
        ),
        if (look == DuoCardStyle.faces) ...[
          Positioned(
            left: 622,
            top: 236,
            child: ShareCardAvatar(url: me.avatarUrl, size: 290),
          ),
          Positioned(
            left: 742,
            top: 452,
            child: ShareCardAvatar(url: friend.avatarUrl, size: 268),
          ),
        ] else ...[
          Positioned(
            left: _left,
            top: 70,
            child: ShareCardAvatar(url: me.avatarUrl, size: 150),
          ),
          Positioned(
            left: 186,
            top: 70,
            child: ShareCardAvatar(url: friend.avatarUrl, size: 150),
          ),
        ],
        Positioned(
          left: namesLeft,
          right: 64,
          top: 80,
          height: 62,
          child: ShareCardLine(
            l10n.duoCardNames(me.name, friend.name),
            style: shareCardTitle(52),
          ),
        ),
        Positioned(
          left: namesLeft,
          right: 64,
          top: 150,
          child: Text(
            l10n.duoCardInCommon(card.comparison.shared.length),
            maxLines: 1,
            style: shareCardText(36),
          ),
        ),
        Positioned(
          left: _left,
          top: 276,
          child: Text(l10n.duoCardAffinity, style: shareCardText(40)),
        ),
        Positioned(
          left: _left - numberSize * 0.05,
          top: 340,
          child: DuoCardPercent(percent: card.percent, size: numberSize),
        ),
        Positioned(
          left: _left,
          width: headlineWidth,
          top: 676,
          height: 70,
          child: ShareCardLine(card.headline(l10n), style: shareCardTitle(58)),
        ),
        if (look == DuoCardStyle.suri)
          // Cut at the waist, so she stands behind the band's edge.
          Positioned(
            right: 24,
            bottom: duoCardSize.height - _bandTop,
            height: 470,
            child: Image(
              image: shareCardAsset(card.isMatch ? 'suri_match' : 'suri_apart'),
            ),
          ),
        if (look == DuoCardStyle.cover)
          ..._coverBand(context)
        else
          ..._band(context),
        Positioned(
          left: 0,
          right: 0,
          top: _footerTop,
          bottom: 0,
          child: ColoredBox(
            color: AppTheme.brandInk,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(_left, 0, 60, 0),
              child: _Footer(card: card),
            ),
          ),
        ),
      ],
    );
  }

  /// The covers side by side, or the only one with its name.
  List<Widget> _band(BuildContext context) {
    final l10n = context.l10n;
    final picks = card.picks;
    final scores = picks.length == 1
        ? duoCardBothScores(l10n, picks.first)
        : null;
    return [
      Positioned(
        left: _left,
        width: 900,
        top: 804,
        height: 54,
        child: ShareCardLine(card.picksLabel(l10n), style: shareCardTitle(44)),
      ),
      if (picks.length == 1) ...[
        Positioned(
          left: _left,
          top: 882,
          child: ShareCardCover(media: picks.first.media, width: 180, edge: 6),
        ),
        Positioned(
          left: 286,
          right: 70,
          top: 882,
          height: 257,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                picks.first.media.title.userPreferred,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: shareCardTitle(50),
              ),
              if (scores != null) ...[
                const SizedBox(height: 12),
                Text(scores, maxLines: 1, style: shareCardText(40)),
              ],
            ],
          ),
        ),
      ] else
        for (final (i, pick) in picks.indexed)
          Positioned(
            left: _left + i * 250,
            top: 876,
            child: ShareCardCover(media: pick.media, width: 190, edge: 6),
          ),
    ];
  }

  /// The best title big, across the yellow and the blue; the rest small.
  List<Widget> _coverBand(BuildContext context) {
    final l10n = context.l10n;
    final top = card.picks.first;
    final rest = card.picks.skip(1);
    final isAlone = rest.isEmpty;
    final width = isAlone ? 400.0 : 380.0;
    final coverTop = isAlone ? 470.0 : 300.0;
    final scores = duoCardBothScores(l10n, top);
    final caption = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          top.media.title.userPreferred,
          maxLines: isAlone ? 3 : 2,
          overflow: TextOverflow.ellipsis,
          style: shareCardTitle(isAlone ? 56 : 46),
        ),
        if (scores != null) ...[
          const SizedBox(height: 12),
          Text(scores, maxLines: 1, style: shareCardText(isAlone ? 40 : 36)),
        ],
      ],
    );
    return [
      Positioned(
        left: _left,
        width: 510,
        top: 804,
        height: 54,
        child: ShareCardLine(card.picksLabel(l10n), style: shareCardTitle(44)),
      ),
      Positioned(
        left: isAlone ? 610 : 630,
        top: coverTop,
        child: ShareCardCover(media: top.media, width: width, edge: 6),
      ),
      if (isAlone)
        Positioned(left: _left, width: 510, top: 886, child: caption)
      else ...[
        for (final (i, pick) in rest.indexed)
          Positioned(
            left: _left + i * 180,
            top: 890,
            child: ShareCardCover(media: pick.media, width: 160, edge: 6),
          ),
        Positioned(left: 630, width: 400, top: 870, child: caption),
      ],
    ];
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.card});

  final DuoCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fight = card.fight;
    return Row(
      children: [
        if (fight != null) ...[
          ShareCardCover(media: fight.media, width: 92),
          const SizedBox(width: 28),
        ],
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: fight == null
                ? [
                    if (card.comparison.bothScoredCount > 0)
                      ShareCardLine(
                        l10n.duoCardNoFight,
                        style: shareCardTitle(42, color: Colors.white),
                      ),
                    ShareCardLine(
                      l10n.duoCardTagline,
                      style: shareCardText(32, color: AppTheme.brandMist),
                    ),
                  ]
                : [
                    Text(
                      l10n.duoCardFight,
                      maxLines: 1,
                      style: shareCardText(32, color: AppTheme.brandSun),
                    ),
                    Text(
                      fight.media.title.userPreferred,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: shareCardTitle(42, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    ShareCardLine(
                      card.fightGave(l10n, fight),
                      style: shareCardText(30, color: AppTheme.brandMist),
                    ),
                  ],
          ),
        ),
        const SizedBox(width: 32),
        const ShareCardLogo(icon: 'icon_sun', size: 88, color: Colors.white),
      ],
    );
  }
}
