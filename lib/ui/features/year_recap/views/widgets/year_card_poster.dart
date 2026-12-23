import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/year_recap.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/share_card_parts.dart';
import 'package:anix/ui/features/year_recap/views/widgets/year_card_shared.dart';
import 'package:flutter/material.dart';

/// How many titles on yellow, next to Suri with her popcorn; the favorite of
/// the year on blue. Without Suri its cover grows into her place.
class YearCardPoster extends StatelessWidget {
  const YearCardPoster({
    super.key,
    required this.recap,
    required this.profile,
    this.showsSuri = false,
  });

  final YearRecap recap;
  final UserProfile profile;
  final bool showsSuri;

  static const double _bandTop = 1060;
  static const double _footerTop = 1610;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final favourite = recap.ranked.first;
    final genre = recap.genres.firstOrNull?.name;
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: AppTheme.brandSun)),
        const Positioned(
          left: 0,
          right: 0,
          top: _bandTop,
          bottom: 0,
          child: ColoredBox(color: AppTheme.brandSky),
        ),
        Positioned(
          left: yearCardSide,
          right: yearCardSide,
          top: 150,
          child: YearCardPerson(profile: profile),
        ),
        Positioned(
          left: yearCardSide - 4,
          right: yearCardSide,
          top: 286,
          height: 170,
          child: ShareCardLine(
            l10n.yearCardMine('${recap.year}'),
            style: shareCardTitle(150),
          ),
        ),
        Positioned(
          left: yearCardSide - 22,
          width: showsSuri ? 580 : 490,
          top: 566,
          height: 380,
          child: ShareCardLine(
            '${recap.count}',
            alignment: Alignment.bottomLeft,
            style: shareCardFigure(460),
          ),
        ),
        Positioned(
          left: yearCardSide,
          width: showsSuri ? 540 : 460,
          top: 972,
          height: 56,
          child: ShareCardLine(
            l10n.yearCardFinished(recap.count),
            style: shareCardTitle(46),
          ),
        ),
        // She sits on the band's edge.
        if (showsSuri)
          Positioned(
            right: 50,
            top: _bandTop - 508,
            height: 514,
            child: Image(image: shareCardAsset('suri_popcorn')),
          ),
        Positioned(
          left: showsSuri ? yearCardSide : 560,
          top: showsSuri ? _bandTop + 52 : _bandTop - 500,
          child: ShareCardCover(
            media: favourite.media,
            width: showsSuri ? 312 : 460,
            edge: 6,
          ),
        ),
        Positioned(
          left: showsSuri ? 430 : yearCardSide,
          right: showsSuri ? 60 : 550,
          top: _bandTop + 60,
          height: 370,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShareCardLine(
                recap.hasFavourite
                    ? l10n.yearCardFavorite
                    : l10n.yearCardHighlight,
                style: shareCardText(42),
              ),
              const SizedBox(height: 12),
              Text(
                favourite.media.title.userPreferred,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: shareCardTitle(showsSuri ? 70 : 58),
              ),
              if (favourite.score > 0) ...[
                const SizedBox(height: 14),
                Text(
                  l10n.yearCardScore(shareCardScore(favourite.score)),
                  style: shareCardTitle(46),
                ),
              ],
            ],
          ),
        ),
        if (genre != null)
          Positioned(
            left: showsSuri ? 430 : yearCardSide,
            right: 60,
            top: _bandTop + 444,
            height: 48,
            child: ShareCardLine(
              l10n.yearCardGenre(genre),
              style: shareCardText(38),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          top: _footerTop,
          bottom: 0,
          child: YearCardFooter(stats: yearCardStats(context, recap)),
        ),
      ],
    );
  }
}
