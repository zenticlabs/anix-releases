import 'package:anix/domain/models/duo_card_style.dart';
import 'package:anix/ui/core/widgets/share_card_sheet.dart';
import 'package:anix/ui/features/duo/view_models/duo_card_view_model.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_card_shared.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_share_card.dart';
import 'package:flutter/material.dart';

/// Picks the look of the image that shares a comparison and sends it.
class DuoCardSheet extends StatelessWidget {
  const DuoCardSheet({super.key, required this.viewModel});

  /// Owned by the route (`AppRoutes.duoCard`), not disposed here.
  final DuoCardViewModel viewModel;

  @override
  Widget build(BuildContext context) => ShareCardSheet<DuoCardStyle>(
    viewModel: viewModel,
    size: duoCardSize,
    pictures: duoCardPictures(viewModel.card),
    labelOf: (l10n, style) => switch (style) {
      DuoCardStyle.suri => l10n.duoCardStyleSuri,
      DuoCardStyle.faces => l10n.duoCardStyleFaces,
      DuoCardStyle.cover => l10n.duoCardStyleCover,
      DuoCardStyle.scoreboard => l10n.duoCardStyleScoreboard,
    },
    cardBuilder: (style, boundaryKey) => DuoShareCard(
      card: viewModel.card,
      style: style,
      boundaryKey: boundaryKey,
    ),
  );
}
