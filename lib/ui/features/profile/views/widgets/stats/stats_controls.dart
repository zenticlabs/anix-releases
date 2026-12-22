import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/chart_readout.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The title of a stats block. With [onToggle], "See all" beside it swaps the
/// chart's readout for a table with every item ([StatsTable]).
class StatsBlockHeader extends StatelessWidget {
  const StatsBlockHeader({
    super.key,
    required this.title,
    this.expanded = false,
    this.onToggle,
  });

  final String title;
  final bool expanded;
  final VoidCallback? onToggle;

  /// The block's padding: the 44 px tall "See all" takes part of the top one,
  /// so titles sit at the same height with and without it.
  static EdgeInsets blockPadding({required bool expandable}) =>
      EdgeInsets.fromLTRB(15, expandable ? 3 : 15, 15, 15);

  @override
  Widget build(BuildContext context) {
    final toggle = onToggle;
    final text = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppTheme.textPrimary,
      ),
    );
    if (toggle == null) return text;

    return Row(
      children: [
        Expanded(child: text),
        Semantics(
          expanded: expanded,
          child: TextButton(
            onPressed: () {
              HapticFeedback.selectionClick();
              toggle();
            },
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.only(left: 12),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              expanded ? context.l10n.seeLess : context.l10n.seeAll,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Show more (+N)" / "Show less" under a shortened list.
class StatsShowMoreButton extends StatelessWidget {
  const StatsShowMoreButton({
    super.key,
    required this.expanded,
    required this.hiddenCount,
    required this.onTap,
  });

  final bool expanded;
  final int hiddenCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Text(
        expanded
            ? context.l10n.showLess
            : context.l10n.showMoreCount(hiddenCount),
      ),
    );
  }
}

/// The numbers a stats [ChartReadout] shows for the selected item: titles,
/// hours or chapters, and mean score.
List<ReadoutValue> statsReadoutValues(
  BuildContext context, {
  required MediaType mediaType,
  required int count,
  required int minutesWatched,
  required int chaptersRead,
  required double meanScore,
}) {
  final l10n = context.l10n;
  final scheme = Theme.of(context).colorScheme;
  final isAnime = mediaType == MediaType.anime;
  return [
    (
      text: formatStatsInt(l10n, count),
      label: l10n.titlesUnit(count),
      color: scheme.primary,
    ),
    (
      text: isAnime
          ? formatStatsHours(l10n, minutesWatched)
          : formatStatsInt(l10n, chaptersRead),
      label: isAnime ? l10n.statsHoursLower : l10n.chaptersUnit(chaptersRead),
      color: AppTheme.textPrimary,
    ),
    (
      text: meanScore > 0 ? ScoreScale.text(meanScore) : '–',
      label: l10n.meanScoreLower,
      color: scheme.secondary,
    ),
  ];
}

/// The value columns of a [StatsTable] with the numbers of
/// [statsReadoutValues].
List<String> statsTableHeaders(AppLocalizations l10n, MediaType mediaType) => [
  l10n.duoTitles,
  mediaType == MediaType.anime ? l10n.statsHours : l10n.chapters,
  l10n.meanScore,
];

/// The same numbers as [statsReadoutValues], as cells under
/// [statsTableHeaders].
List<StatsTableCell> statsTableCells(
  AppLocalizations l10n, {
  required MediaType mediaType,
  required int count,
  required int minutesWatched,
  required int chaptersRead,
  required double meanScore,
}) => [
  statsCountCell(l10n, count),
  statsEffortCell(
    l10n,
    mediaType: mediaType,
    minutesWatched: minutesWatched,
    chaptersRead: chaptersRead,
  ),
  statsMeanCell(meanScore),
];

StatsTableCell statsCountCell(AppLocalizations l10n, int count) => (
  text: formatStatsInt(l10n, count),
  color: AppTheme.textPrimary,
  bold: true,
);

/// Hours watched or chapters read; a dash for none.
StatsTableCell statsEffortCell(
  AppLocalizations l10n, {
  required MediaType mediaType,
  required int minutesWatched,
  required int chaptersRead,
}) {
  final isAnime = mediaType == MediaType.anime;
  final text = (isAnime ? minutesWatched : chaptersRead) <= 0
      ? '–'
      : isAnime
      ? formatStatsHours(l10n, minutesWatched)
      : formatStatsInt(l10n, chaptersRead);
  return (text: text, color: null, bold: false);
}

StatsTableCell statsMeanCell(double meanScore) => (
  text: meanScore > 0 ? ScoreScale.text(meanScore) : '–',
  color: null,
  bold: false,
);
