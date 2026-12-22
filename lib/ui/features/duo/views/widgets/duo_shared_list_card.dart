import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// One shared title, scores face to face: yours on the left (primary), the
/// friend's on the right (secondary), the cover and how far apart you are
/// between them. Sits on the page between hairlines.
class DuoSharedListCard extends StatelessWidget {
  const DuoSharedListCard({
    super.key,
    required this.item,
    required this.comparison,
    required this.onTap,
  });

  final DuoSharedItem item;
  final DuoComparison comparison;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final media = item.media;
    final (note, noteColor) = _verdict(context.l10n);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppTheme.surfaceElevated)),
        ),
        child: Row(
          children: [
            _Score(
              entry: item.myEntry,
              scoreFormat: comparison.me.scoreFormat,
              color: scheme.primary,
            ),
            const SizedBox(width: 10),
            MediaCover(
              imageUrl: media.bestCover,
              coverColorHex: media.coverColorHex,
              width: 46,
              height: 66,
              borderRadius: 8,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    media.title.userPreferred,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: noteColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            _Score(
              entry: item.friendEntry,
              scoreFormat: comparison.friend.scoreFormat,
              color: scheme.secondary,
            ),
          ],
        ),
      ),
    );
  }

  /// "Same score", "Apart by 4" (amber) or, unscored, both progresses.
  (String, Color) _verdict(AppLocalizations l10n) {
    if (!item.bothScored) {
      return (
        '${_formatSharedEntryProgress(l10n, item.myEntry)} · '
            '${_formatSharedEntryProgress(l10n, item.friendEntry)}',
        AppTheme.textSecondary,
      );
    }
    final gap100 = item.normalizedScoreDifference(
      comparison.me.scoreFormat,
      comparison.friend.scoreFormat,
    );
    if (gap100 < 0.5) return (l10n.duoSameScore, AppTheme.textSecondary);
    final gap = ScoreScale.fromHundred(gap100);
    final label = gap == gap.roundToDouble()
        ? gap.toStringAsFixed(0)
        : gap.toStringAsFixed(1);
    return gap100 >= 30
        ? (l10n.duoScoresApart(label), AppTheme.scoreAmber)
        : (l10n.duoScoreGap(label), AppTheme.textSecondary);
  }
}

/// One side's score, big; a dash when unscored.
class _Score extends StatelessWidget {
  const _Score({
    required this.entry,
    required this.scoreFormat,
    required this.color,
  });

  final MediaListEntry entry;
  final String scoreFormat;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          entry.score > 0
              ? MediaListQuery.formatScoreValue(
                  entry.score,
                  scoreFormat: scoreFormat,
                )
              : '–',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: entry.score > 0 ? color : AppTheme.textMuted,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ),
    );
  }
}

String _formatSharedEntryProgress(AppLocalizations l10n, MediaListEntry entry) {
  final total = entry.media.totalUnits;
  final unit = entry.media.unitLabel(l10n);
  switch (entry.status) {
    case MediaListStatus.completed:
      return total != null
          ? l10n.duoCompletedWithTotal(total, unit)
          : l10n.completed;
    case MediaListStatus.current:
    case MediaListStatus.repeating:
      return total != null
          ? '${entry.progress}/$total $unit'
          : '${entry.progress} $unit';
    case MediaListStatus.planning:
      return l10n.planning;
    case MediaListStatus.paused:
      return l10n.pausedProgress(entry.progress, unit);
    case MediaListStatus.dropped:
      return l10n.droppedProgress(entry.progress, unit);
  }
}
