import 'package:anix/domain/models/duo_card_style.dart';
import 'package:anix/domain/utils/duo_card.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/share_card_frame.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_card_poster.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_card_scoreboard.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_card_shared.dart';
import 'package:flutter/material.dart';

/// The image that shares a comparison, in one of its looks.
class DuoShareCard extends StatelessWidget {
  const DuoShareCard({
    super.key,
    required this.card,
    required this.style,
    this.boundaryKey,
  });

  final DuoCard card;
  final DuoCardStyle style;
  final GlobalKey? boundaryKey;

  @override
  Widget build(BuildContext context) => ShareCardFrame(
    size: duoCardSize,
    boundaryKey: boundaryKey,
    label: context.l10n.duoCardImageLabel(
      card.comparison.me.name,
      card.comparison.friend.name,
      card.percent,
    ),
    child: style == DuoCardStyle.scoreboard
        ? DuoCardScoreboard(card: card)
        : DuoCardPoster(card: card, style: style),
  );
}
