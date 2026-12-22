import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/models/year_card_style.dart';
import 'package:anix/domain/utils/year_recap.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/share_card_frame.dart';
import 'package:anix/ui/features/year_recap/views/widgets/year_card_months.dart';
import 'package:anix/ui/features/year_recap/views/widgets/year_card_numbers.dart';
import 'package:anix/ui/features/year_recap/views/widgets/year_card_podium.dart';
import 'package:anix/ui/features/year_recap/views/widgets/year_card_poster.dart';
import 'package:anix/ui/features/year_recap/views/widgets/year_card_shared.dart';
import 'package:flutter/material.dart';

/// The picture that shares someone's year, in one of its looks.
class YearShareCard extends StatelessWidget {
  const YearShareCard({
    super.key,
    required this.recap,
    required this.profile,
    required this.style,
    this.showsSuri = true,
    this.boundaryKey,
  });

  final YearRecap recap;
  final UserProfile profile;
  final YearCardStyle style;

  /// Whether she is on the looks that have her.
  final bool showsSuri;
  final GlobalKey? boundaryKey;

  @override
  Widget build(BuildContext context) => ShareCardFrame(
    size: yearCardSize,
    boundaryKey: boundaryKey,
    label: context.l10n.yearCardImageLabel(
      profile.name,
      recap.count,
      '${recap.year}',
    ),
    child: switch (style) {
      YearCardStyle.poster => YearCardPoster(
        recap: recap,
        profile: profile,
        showsSuri: showsSuri,
      ),
      YearCardStyle.podium => YearCardPodium(
        recap: recap,
        profile: profile,
        showsSuri: showsSuri,
      ),
      YearCardStyle.months => YearCardMonths(recap: recap, profile: profile),
      YearCardStyle.numbers => YearCardNumbers(recap: recap, profile: profile),
    },
  );
}
