import 'package:anix/domain/models/year_card_style.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/app_switch_tile.dart';
import 'package:anix/ui/core/widgets/share_card_sheet.dart';
import 'package:anix/ui/features/year_recap/view_models/year_card_view_model.dart';
import 'package:anix/ui/features/year_recap/views/widgets/year_card_shared.dart';
import 'package:anix/ui/features/year_recap/views/widgets/year_share_card.dart';
import 'package:flutter/material.dart';

/// Picks the look of the picture that shares the viewer's year and sends it.
class YearCardSheet extends StatelessWidget {
  const YearCardSheet({super.key, required this.viewModel});

  /// Owned by the route (`AppRoutes.yearCard`), not disposed here.
  final YearCardViewModel viewModel;

  @override
  Widget build(BuildContext context) => ShareCardSheet<YearCardStyle>(
    viewModel: viewModel,
    size: yearCardSize,
    pictures: yearCardPictures(viewModel.recap, viewModel.profile),
    labelOf: (l10n, style) => switch (style) {
      YearCardStyle.poster => l10n.yearCardStylePoster,
      YearCardStyle.podium => l10n.yearCardStylePodium,
      YearCardStyle.months => l10n.yearCardStyleMonths,
      YearCardStyle.numbers => l10n.yearCardStyleNumbers,
    },
    cardBuilder: (style, boundaryKey) => YearShareCard(
      recap: viewModel.recap,
      profile: viewModel.profile,
      style: style,
      showsSuri: viewModel.showsSuri,
      boundaryKey: boundaryKey,
    ),
    // Keeps its place where there is no Suri, so the button stays put.
    optionBuilder: (style) => Visibility(
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      visible: style.hasSuri,
      child: AppSwitchTile(
        title: context.l10n.yearCardShowSuri,
        value: viewModel.showsSuri,
        onChanged: style.hasSuri ? viewModel.setShowsSuri : null,
        padding: const EdgeInsets.fromLTRB(20, 0, 10, 0),
      ),
    ),
  );
}
