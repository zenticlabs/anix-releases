import 'dart:math' as math;

import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/year_recap.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/share_card_parts.dart';
import 'package:anix/ui/features/year_recap/views/widgets/year_card_shared.dart';
import 'package:flutter/material.dart';

/// Blocks of color, one number or chart each.
class YearCardNumbers extends StatelessWidget {
  const YearCardNumbers({
    super.key,
    required this.recap,
    required this.profile,
  });

  final YearRecap recap;
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hours = recap.animeHours;
    final isManga = hours == 0 && recap.chapters > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 290,
          color: AppTheme.brandCream,
          padding: const EdgeInsets.fromLTRB(yearCardSide, 150, 60, 0),
          alignment: Alignment.topLeft,
          child: YearCardPerson(
            profile: profile,
            text: l10n.yearCardOf(profile.name, '${recap.year}'),
            textSize: 72,
          ),
        ),
        SizedBox(
          height: 450,
          child: Row(
            children: [
              _NumberTile(
                color: AppTheme.brandSun,
                figure: '${recap.count}',
                label: l10n.yearCardFinished(recap.count),
                note: recap.mangaCount == 0
                    ? l10n.yearCardOnlyAnime
                    : recap.animeCount == 0
                    ? l10n.yearCardOnlyManga
                    : l10n.yearCardAnimeAndManga(
                        recap.animeCount,
                        recap.mangaCount,
                      ),
              ),
              if (isManga)
                _NumberTile(
                  color: AppTheme.brandSky,
                  figure: yearCardNumber(context, recap.chapters),
                  label: l10n.yearCardChapters(recap.chapters),
                )
              else
                _NumberTile(
                  color: AppTheme.brandSky,
                  figure: yearCardNumber(context, hours),
                  label: l10n.yearCardHoursOfAnime(hours),
                  note: recap.animeDays == 0
                      ? null
                      : l10n.yearCardAboutDays(recap.animeDays),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 640,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ShareCardPicture(
                  url: recap.ranked.first.media.bestCover,
                  fallback: AppIcons.movie,
                  iconSize: 160,
                ),
              ),
              Expanded(child: _FavouriteAndGenres(recap: recap)),
            ],
          ),
        ),
        Expanded(child: _MonthBars(recap: recap)),
      ],
    );
  }
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.color,
    required this.figure,
    required this.label,
    this.note,
  });

  final Color color;
  final String figure;
  final String label;
  final String? note;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      color: color,
      padding: const EdgeInsets.fromLTRB(60, 0, 40, 0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 208,
            child: ShareCardLine(
              figure,
              alignment: Alignment.bottomLeft,
              style: shareCardFigure(250),
            ),
          ),
          const SizedBox(height: 22),
          ShareCardLine(label, style: shareCardTitle(44)),
          const SizedBox(height: 8),
          ShareCardLine(note ?? '', style: shareCardText(33)),
        ],
      ),
    ),
  );
}

class _FavouriteAndGenres extends StatelessWidget {
  const _FavouriteAndGenres({required this.recap});

  final YearRecap recap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final favourite = recap.ranked.first;
    final most = recap.genres.firstOrNull?.count ?? 1;
    return Container(
      color: AppTheme.brandCream,
      padding: const EdgeInsets.fromLTRB(56, 44, 50, 44),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShareCardLine(
            recap.hasFavourite ? l10n.yearCardFavorite : l10n.yearCardHighlight,
            style: shareCardText(34),
          ),
          const SizedBox(height: 8),
          Text(
            favourite.media.title.userPreferred,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: shareCardTitle(50),
          ),
          if (favourite.score > 0) ...[
            const SizedBox(height: 8),
            Text(
              l10n.yearCardScore(shareCardScore(favourite.score)),
              style: shareCardText(36),
            ),
          ],
          const Spacer(),
          for (final (i, genre) in recap.genres.indexed) ...[
            SizedBox(height: i == 0 ? 0 : 20),
            Row(
              children: [
                Expanded(
                  child: ShareCardLine(genre.name, style: shareCardText(33)),
                ),
                const SizedBox(width: 12),
                Text('${genre.count}', style: shareCardText(33)),
              ],
            ),
            const SizedBox(height: 8),
            FractionallySizedBox(
              widthFactor: genre.count / most,
              child: Container(
                height: 18,
                decoration: BoxDecoration(
                  color: i == 0 ? AppTheme.brandSun : AppTheme.brandSky,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MonthBars extends StatelessWidget {
  const _MonthBars({required this.recap});

  final YearRecap recap;

  static const double _tallest = 190;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busiest = recap.busiestMonth;
    final most = busiest == null ? 1 : recap.months[busiest - 1].count;
    return Container(
      color: AppTheme.brandInk,
      padding: const EdgeInsets.fromLTRB(yearCardSide, 40, yearCardSide, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (busiest != null)
            ShareCardLine(
              l10n.yearCardBusiest(yearCardMonth(context, busiest, full: true)),
              style: shareCardTitle(38, color: Colors.white),
            ),
          const Spacer(),
          if (busiest != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, month) in recap.months.indexed)
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: 54,
                          height: month.count == 0
                              ? 10
                              : math.max(26, _tallest * month.count / most),
                          decoration: BoxDecoration(
                            color: month.count == 0
                                ? Color.alphaBlend(
                                    Colors.white.withValues(alpha: 0.14),
                                    AppTheme.brandInk,
                                  )
                                : i + 1 == busiest
                                ? AppTheme.brandSun
                                : AppTheme.brandSky,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: 70,
                          child: ShareCardLine(
                            yearCardMonth(context, i + 1),
                            alignment: Alignment.center,
                            style: shareCardText(
                              28,
                              color: i + 1 == busiest
                                  ? AppTheme.brandSun
                                  : AppTheme.brandMist,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: ShareCardLine(
                  recap.animeHours > 0 && recap.chapters > 0
                      ? l10n.yearCardMoreChapters(
                          yearCardNumber(context, recap.chapters),
                        )
                      : l10n.yearCardNext('${recap.year + 1}'),
                  style: shareCardTitle(42, color: Colors.white),
                ),
              ),
              const SizedBox(width: 50),
              const ShareCardLogo(
                icon: 'icon_sun',
                size: 74,
                color: Colors.white,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
