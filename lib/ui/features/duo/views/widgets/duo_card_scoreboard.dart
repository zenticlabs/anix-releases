import 'package:anix/domain/utils/duo_card.dart';
import 'package:anix/domain/utils/duo_stats.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/share_card_parts.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_card_shared.dart';
import 'package:flutter/material.dart';

/// The scoreboard: one side per person and, on the table between them, what
/// each gave the titles they love and the one they fight over.
class DuoCardScoreboard extends StatelessWidget {
  const DuoCardScoreboard({super.key, required this.card});

  final DuoCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final me = card.comparison.me;
    final friend = card.comparison.friend;
    final fight = card.fight;
    final label = card.picksLabel(l10n);
    final rows = [
      for (final pick in card.picks.take(fight == null ? 3 : 2)) (label, pick),
      if (fight != null) (l10n.duoCardFight, fight),
    ];

    return Stack(
      children: [
        const Positioned.fill(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ColoredBox(color: AppTheme.brandSun)),
              Expanded(child: ColoredBox(color: AppTheme.brandSky)),
            ],
          ),
        ),
        Positioned(
          left: 60,
          right: 60,
          top: 52,
          height: 84,
          child: ShareCardLine(
            card.headline(l10n),
            alignment: Alignment.center,
            style: shareCardTitle(68),
          ),
        ),
        for (final (left, person) in [(0.0, me), (540.0, friend)]) ...[
          Positioned(
            left: left + 130,
            top: 170,
            child: ShareCardAvatar(url: person.avatarUrl, size: 280, ring: 10),
          ),
          Positioned(
            left: left + 30,
            width: 480,
            top: 474,
            height: 64,
            child: ShareCardLine(
              person.name,
              alignment: Alignment.center,
              style: shareCardTitle(50),
            ),
          ),
        ],
        Positioned(
          left: 420,
          top: 244,
          child: Container(
            width: 240,
            height: 240,
            decoration: const BoxDecoration(
              color: AppTheme.brandInk,
              shape: BoxShape.circle,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DuoCardPercent(
                  percent: card.percent,
                  size: card.percent >= 100 ? 84 : 104,
                  color: Colors.white,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 190,
                  child: ShareCardLine(
                    l10n.duoAffinityLabel,
                    alignment: Alignment.center,
                    style: shareCardText(28, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 50,
          right: 50,
          top: 574,
          height: 640,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: AppTheme.brandInk, width: 8),
                borderRadius: BorderRadius.circular(44),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(44),
              child: ColoredBox(
                color: AppTheme.brandCream,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (rows.isEmpty)
                      Expanded(
                        child: Center(
                          child: Text(label, style: shareCardTitle(50)),
                        ),
                      ),
                    for (final (i, (kind, title)) in rows.indexed) ...[
                      if (i > 0)
                        const SizedBox(
                          height: 8,
                          child: ColoredBox(color: AppTheme.brandInk),
                        ),
                      Expanded(
                        child: _Row(kind: kind, title: title),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 60,
          right: 60,
          top: 1214,
          bottom: 0,
          child: Row(
            children: [
              Expanded(
                child: ShareCardLine(
                  l10n.duoCardInCommon(card.comparison.shared.length),
                  style: shareCardText(36),
                ),
              ),
              const SizedBox(width: 60),
              const ShareCardLogo(
                icon: 'icon_ink',
                size: 72,
                color: AppTheme.brandInk,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.kind, required this.title});

  final String kind;
  final DuoScoredTitle title;

  Widget _score(double score) => SizedBox(
    width: 160,
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(shareCardScore(score), style: shareCardFigure(96)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 28),
    child: Row(
      children: [
        _score(title.mine),
        const SizedBox(width: 12),
        ShareCardCover(media: title.media, width: 118),
        const SizedBox(width: 28),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShareCardLine(kind, style: shareCardText(30)),
              const SizedBox(height: 6),
              Text(
                title.media.title.userPreferred,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: shareCardTitle(42),
              ),
            ],
          ),
        ),
        _score(title.friend),
      ],
    ),
  );
}
