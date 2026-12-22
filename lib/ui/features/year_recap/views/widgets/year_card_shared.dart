import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/year_recap.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/share_card_parts.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// A story, in pixels. Its first ~160 stay plain: that is where the apps it
/// is posted on write over it.
const Size yearCardSize = Size(1080, 1920);

const double yearCardSide = 70;

/// Every picture the cards of [recap] draw.
List<ImageProvider> yearCardPictures(YearRecap recap, UserProfile profile) => [
  ...shareCardPictures([
    profile.avatarUrl,
    for (final title in recap.ranked.take(3)) title.media.bestCover,
    for (final month in recap.months) month.best?.bestCover,
  ]),
  for (final name in ['suri_popcorn', 'suri_lying', 'icon_sun', 'icon_ink'])
    shareCardAsset(name),
];

/// "Jul" or "July" ([full]), without the period some languages add.
String yearCardMonth(BuildContext context, int month, {bool full = false}) {
  final locale = Localizations.localeOf(context).toString();
  final date = DateTime(2000, month);
  return full
      ? DateFormat.MMMM(locale).format(date)
      : DateFormat.MMM(locale).format(date).replaceAll('.', '');
}

String yearCardNumber(BuildContext context, int number) =>
    NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    ).format(number);

typedef YearCardStat = ({String figure, String label});

/// The numbers worth writing besides how many titles: what is zero is left
/// out, and the fullest month takes its place.
List<YearCardStat> yearCardStats(BuildContext context, YearRecap recap) {
  final l10n = context.l10n;
  final busiest = recap.busiestMonth;
  return [
    if (recap.animeHours > 0)
      (
        figure: '${yearCardNumber(context, recap.animeHours)} h',
        label: l10n.yearCardOfAnime,
      ),
    if (recap.chapters > 0)
      (
        figure: yearCardNumber(context, recap.chapters),
        label: l10n.yearCardChapters(recap.chapters),
      ),
    if (busiest != null)
      (
        figure: '${recap.months[busiest - 1].count}',
        label: l10n.yearCardInMonth(
          yearCardMonth(context, busiest, full: true),
        ),
      ),
  ];
}

/// Whose year it is.
class YearCardPerson extends StatelessWidget {
  const YearCardPerson({
    super.key,
    required this.profile,
    this.text,
    this.textSize = 48,
  });

  final UserProfile profile;

  /// In place of their name alone.
  final String? text;
  final double textSize;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Padding(
        padding: const EdgeInsets.all(6),
        child: ShareCardAvatar(url: profile.avatarUrl, size: 92, ring: 6),
      ),
      const SizedBox(width: 24),
      Expanded(
        child: ShareCardLine(
          text ?? profile.name,
          style: shareCardTitle(textSize),
        ),
      ),
    ],
  );
}

/// The band at the foot: up to two numbers and the logo.
class YearCardFooter extends StatelessWidget {
  const YearCardFooter({super.key, required this.stats, this.isDark = true});

  final List<YearCardStat> stats;

  /// On ink, or on yellow.
  final bool isDark;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: isDark ? AppTheme.brandInk : AppTheme.brandSun,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: yearCardSide),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, stat) in stats.take(2).indexed) ...[
                    if (i > 0) const SizedBox(width: 70),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stat.figure,
                          style: shareCardFigure(
                            100,
                            color: isDark
                                ? AppTheme.brandSun
                                : AppTheme.brandInk,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          stat.label,
                          style: shareCardText(
                            36,
                            color: isDark ? Colors.white : AppTheme.brandInk,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 50),
          ShareCardLogo(
            icon: isDark ? 'icon_sun' : 'icon_ink',
            size: 74,
            color: isDark ? Colors.white : AppTheme.brandInk,
          ),
        ],
      ),
    ),
  );
}
