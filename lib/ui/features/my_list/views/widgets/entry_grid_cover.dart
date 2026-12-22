import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/cover_foot.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_progress_count.dart';
import 'package:flutter/material.dart';

/// A grid cover with the one fact that matters about its entry written on the
/// darkened foot: the progress, what comes next, the length or the score.
class EntryGridCover extends StatelessWidget {
  const EntryGridCover({super.key, required this.entry, required this.radius});

  static const double aspectRatio = 0.70;

  final MediaListEntry entry;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          MediaCover(
            imageUrl: entry.media.bestCover,
            coverColorHex: entry.media.coverColorHex,
            borderRadius: radius,
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CoverFoot(
              radius: radius,
              child: _Fact(entry: entry),
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.entry});

  static const double _fontSize = 12;

  final MediaListEntry entry;

  Widget _text(String text, [Color color = AppTheme.textPrimary]) => Text(
    text,
    maxLines: 1,
    style: TextStyle(
      fontSize: _fontSize,
      fontWeight: FontWeight.w600,
      color: color,
      fontFeatures: AppTheme.tabularFigures,
    ),
  );

  Widget _row(Widget lead, Widget text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [lead, const SizedBox(width: 5), text],
  );

  Widget _completed(AppLocalizations l10n) {
    final fact = entry.score > 0
        ? AppScoreBadge(
            score100: AppScoreBadge.inferScore100(
              entry.score,
              scoreFormat: ScoreScale.format,
            ),
            displayText: formatEntryScore(entry.score),
            contextType: AppScoreContext.table,
            fontSize: 11,
            emphasizeMinimal: true,
            suffixColor: AppTheme.textSecondary,
          )
        : _row(
            const Icon(AppIcons.check, size: 14, color: AppTheme.textPrimary),
            _text(
              entry.media.type == MediaType.manga
                  ? l10n.readShort
                  : l10n.watchedShort,
            ),
          );
    return entry.repeat > 0
        ? _row(fact, _text('${entry.repeat}x', AppTheme.textSecondary))
        : fact;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final media = entry.media;
    if (entry.status == MediaListStatus.completed) return _completed(l10n);

    final status = mediaAiringStatusStyle(l10n, media);
    if (!media.isReleased && status != null) {
      return _text(status.label, status.color);
    }
    if (entry.status == MediaListStatus.planning && entry.progress == 0) {
      final total = media.totalUnits;
      if (total != null) return _text('$total ${media.unitLabel(l10n)}');
      if (status != null) return _text(status.label, status.color);
    }

    final next = media.nextAiringEpisode;
    if (next != null && entry.isFollowed) {
      final behind = media.airedEpisodes! - entry.progress;
      if (behind > 0) return _text(l10n.countToWatch(behind), scheme.primary);
      final left = next.airingDateTime.difference(DateTime.now());
      if (!left.isNegative && status != null) {
        return _text(
          left.inDays >= 1
              ? l10n.airsInDays(left.inDays)
              : l10n.airsIn(next.countdownLabel(l10n)),
          status.color,
        );
      }
    }

    final count = EntryProgressCount(
      entry: entry,
      isShort: true,
      fontSize: _fontSize,
    );
    final progress = entry.progressRatio;
    if (progress == null) return count;
    return _row(
      SizedBox.square(
        dimension: 10,
        child: CircularProgressIndicator(
          value: progress,
          strokeWidth: 2.5,
          backgroundColor: AppTheme.textPrimary.withValues(alpha: 0.22),
        ),
      ),
      count,
    );
  }
}
