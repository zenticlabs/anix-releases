import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/balanced_text.dart';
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

/// What the card says of [group]: "2 of 3 seasons • 2023–2025".
String seriesCardMeta(AppLocalizations l10n, SeriesGroup group) {
  final from = group.completed.first.media.releaseYear;
  final to = group.completed.last.media.releaseYear;
  return [
    switch (group.unfinished) {
      null => seriesCountText(l10n, group),
      (:final count, :final total, inSeasons: true) => l10n.seriesSeasonsOf(
        count,
        total,
      ),
      (:final count, :final total, inSeasons: false) => l10n.seriesTitlesOf(
        count,
        total,
      ),
    },
    if (from != null) from == to || to == null ? '$from' : '$from–$to',
  ].join(' • ');
}

/// Its length and year: "24 episodes • 2025".
String seriesPartMeta(AppLocalizations l10n, Media media) => [
  if (media.format == 'MOVIE')
    media.formatLabel(l10n)
  else if (media.episodes case final episodes?)
    l10n.seriesEpisodes(episodes),
  if (media.releaseYear case final year?) '$year',
].join(' • ');

/// A score, or a mean of scores, in the user's own system.
class SeriesScore extends StatelessWidget {
  const SeriesScore(this.score, {super.key, this.fontSize});

  final double score;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final rounded = ScoreScale.format == 'POINT_100'
        ? score.roundToDouble()
        : (score * 10).round() / 10;
    return AppScoreBadge(
      score100: AppScoreBadge.inferScore100(
        score,
        scoreFormat: ScoreScale.format,
      ),
      displayText: formatEntryScore(rounded),
      emphasizeMinimal: true,
      fontSize: fontSize,
    );
  }
}

/// The body of a series' card, on the same grid as a completed title's
/// (`EntryTrackingCard`), since both share the list: covers as wide as a single
/// one, the title with its score, genres, [meta] and when it was finished.
class SeriesCardFrame extends StatelessWidget {
  const SeriesCardFrame({
    super.key,
    required this.covers,
    required this.title,
    required this.score,
    required this.genres,
    required this.meta,
    required this.finished,
    required this.onTap,
  });

  /// As wide as a single title's cover.
  static const coversWidth = 90.0;

  final Widget covers;
  final String title;
  final double score;
  final List<String> genres;
  final String meta;

  /// Whose date the foot shows.
  final MediaListEntry finished;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      _frame(context, entryFinishedText(context, finished));

  Widget _frame(BuildContext context, String? finishedText) => DecoratedBox(
    decoration: AppTheme.coverCardDecoration(radius: 20),
    child: Material(
      type: MaterialType.transparency,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 104),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: coversWidth, child: covers),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(13, 11, 11, 9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: BalancedText(
                                    title,
                                    maxLines: 2,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                if (score > 0) ...[
                                  const SizedBox(width: 8),
                                  SeriesScore(score),
                                ],
                              ],
                            ),
                            if (genres.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                genres.take(3).join('  '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.textSecondary.withValues(
                                    alpha: 0.80,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 5),
                            Text(
                              meta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        if (finishedText != null)
                          EntryFinishedLine(text: finishedText),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
