import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/year_recap.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/share_card_parts.dart';
import 'package:anix/ui/features/year_recap/views/widgets/year_card_shared.dart';
import 'package:flutter/material.dart';

/// The three best titles on their steps, Suri lying on the first cover.
/// Without her the podium grows to where she was, with room for the scores.
class YearCardPodium extends StatelessWidget {
  const YearCardPodium({
    super.key,
    required this.recap,
    required this.profile,
    this.showsSuri = true,
  });

  final YearRecap recap;
  final UserProfile profile;
  final bool showsSuri;

  static const double _footerTop = 1610;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ranked = recap.ranked;
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: AppTheme.brandSky)),
        Positioned(
          left: yearCardSide,
          right: yearCardSide,
          top: 150,
          child: YearCardPerson(profile: profile),
        ),
        Positioned(
          left: yearCardSide - 2,
          right: yearCardSide,
          top: 280,
          height: 236,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: Text(
              l10n.yearCardPodium('${recap.year}'),
              style: shareCardTitle(104),
            ),
          ),
        ),
        if (ranked.length > 1)
          _Step(
            place: 2,
            title: ranked[1],
            left: 40,
            top: showsSuri ? 1296 : 1230,
            cover: showsSuri ? 264 : 306,
            showsScore: !showsSuri,
          ),
        if (ranked.length > 2)
          _Step(
            place: 3,
            title: ranked[2],
            left: 718,
            top: showsSuri ? 1362 : 1284,
            cover: showsSuri ? 248 : 290,
            showsScore: !showsSuri,
          ),
        _Step(
          place: 1,
          title: ranked[0],
          left: 362,
          top: showsSuri ? 1236 : 1150,
          cover: showsSuri ? 296 : 344,
          showsScore: !showsSuri,
        ),
        // On the first cover's top, over its outline.
        if (showsSuri)
          Positioned(
            left: 345,
            top: 1236 - 296 * ShareCardCover.heightRatio - 252,
            width: 390,
            child: Image(image: shareCardAsset('suri_lying')),
          ),
        Positioned(
          left: 0,
          right: 0,
          top: _footerTop,
          bottom: 0,
          child: YearCardFooter(
            stats: [
              (
                figure: '${recap.count}',
                label: l10n.yearCardTitles(recap.count),
              ),
              ...yearCardStats(context, recap),
            ],
          ),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.place,
    required this.title,
    required this.left,
    required this.top,
    required this.cover,
    required this.showsScore,
  });

  final int place;
  final YearTitle title;
  final double left;

  /// Where the step starts; the cover stands on it.
  final double top;
  final double cover;
  final bool showsScore;

  @override
  Widget build(BuildContext context) {
    final isFirst = place == 1;
    final width = isFirst ? 356.0 : 322.0;
    return Positioned(
      left: left,
      width: width,
      top: top - cover * ShareCardCover.heightRatio,
      height:
          YearCardPodium._footerTop - top + cover * ShareCardCover.heightRatio,
      child: Column(
        children: [
          ShareCardCover(media: title.media, width: cover, edge: 6),
          Expanded(
            child: Container(
              width: width,
              padding: EdgeInsets.fromLTRB(18, isFirst ? 40 : 34, 18, 0),
              decoration: BoxDecoration(
                color: isFirst ? AppTheme.brandSun : AppTheme.brandCream,
                border: const Border(
                  left: BorderSide(color: AppTheme.brandInk, width: 6),
                  right: BorderSide(color: AppTheme.brandInk, width: 6),
                  top: BorderSide(color: AppTheme.brandInk, width: 6),
                ),
              ),
              child: Column(
                children: [
                  Text('$place', style: shareCardFigure(isFirst ? 170 : 104)),
                  const SizedBox(height: 18),
                  Text(
                    title.media.title.userPreferred,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: shareCardTitle(isFirst ? 40 : 33),
                  ),
                  if (showsScore && title.score > 0) ...[
                    const SizedBox(height: 12),
                    ShareCardLine(
                      context.l10n.yearCardScore(shareCardScore(title.score)),
                      alignment: Alignment.center,
                      style: shareCardText(isFirst ? 36 : 31),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
