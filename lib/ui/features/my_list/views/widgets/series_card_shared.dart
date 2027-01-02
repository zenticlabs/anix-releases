import 'package:anix/domain/models/series_group.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:flutter/material.dart';

/// "2nd season" when the title says so, else the title itself.
String seriesPartName(AppLocalizations l10n, SeriesPart part) =>
    switch (part.number) {
      null => part.media.title.userPreferred,
      (:final season, part: null) => l10n.seriesSeason(season),
      (:final season, part: final number?) => l10n.seriesSeasonPart(
        season,
        number,
      ),
    };

/// "3 seasons", or "5 titles" when they aren't all numbered seasons.
String seriesCountText(AppLocalizations l10n, SeriesGroup group) =>
    switch (group.seasonCount) {
      null => l10n.titlesCount(group.completed.length),
      final count => l10n.seriesSeasons(count),
    };

/// A score, or a mean of scores, in the user's own system.
class SeriesScore extends StatelessWidget {
  const SeriesScore(this.score, {super.key, this.fontSize = 14});

  final double score;
  final double fontSize;

  @override
  Widget build(BuildContext context) => AppScoreBadge(
    score100: AppScoreBadge.inferScore100(
      score,
      scoreFormat: ScoreScale.format,
    ),
    displayText: formatOwnScore(score),
    showsStar: false,
    fontSize: fontSize,
  );
}
