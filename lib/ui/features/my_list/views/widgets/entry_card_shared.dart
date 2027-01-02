import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:flutter/material.dart';

/// Small button on a list card. It looks [minHeight] tall but takes taps over
/// at least [touchExtent].
class EntrySubtleActionButton extends StatelessWidget {
  const EntrySubtleActionButton({
    super.key,
    required this.onTap,
    required this.child,
    this.minHeight = 34,
    this.radius = 10,
    this.padding = 11,
  });

  static const double touchExtent = 44;

  final VoidCallback onTap;
  final Widget child;
  final double minHeight;
  final double radius;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: touchExtent,
          minHeight: touchExtent,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Material(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(radius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: touchExtent,
                  minHeight: minHeight,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: padding),
                  child: Center(widthFactor: 1, heightFactor: 1, child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String formatEntryScore(double score) =>
    score % 1 == 0 ? score.toInt().toString() : score.toStringAsFixed(1);

/// A score or a mean, in the user's own system.
String formatOwnScore(double score) => formatEntryScore(
  ScoreScale.format == 'POINT_100'
      ? score.roundToDouble()
      : (score * 10).round() / 10,
);

/// What a title's page says comes next: of one being followed, the episodes
/// or chapters left, else when the next one airs. Otherwise how it stands, and
/// nothing once it is over.
String? entryNextLabel(AppLocalizations l10n, MediaListEntry entry) {
  final media = entry.media;
  if (media.status == 'FINISHED') {
    final left = MediaListQuery.remaining(entry);
    if (!entry.isFollowed || left == null || left <= 0) return null;
    return media.type == MediaType.manga
        ? l10n.chaptersToRead(left)
        : l10n.episodesToWatch(left);
  }
  final standing = switch (media.status) {
    'RELEASING' => l10n.releasing,
    'NOT_YET_RELEASED' => l10n.comingSoon,
    'HIATUS' => l10n.hiatus,
    'CANCELLED' => l10n.cancelled,
    _ => null,
  };
  final next = media.nextAiringEpisode;
  if (next == null || standing == null || !entry.isFollowed) return standing;
  final behind = next.episode - 1 - entry.progress;
  if (behind > 0) return l10n.episodesToWatch(behind);
  final left = next.airingDateTime.difference(DateTime.now());
  if (left.isNegative) return standing;
  return left.inDays >= 1
      ? l10n.nextEpisodeInDays(left.inDays, next.episode)
      : l10n.nextEpisodeIn(next.episode, next.countdownLabel(l10n));
}

/// "42 / 201", or "42 / ?" while the total is unknown.
String entryProgressNumbers(AppLocalizations l10n, MediaListEntry entry) {
  final media = entry.media;
  final progress = entry.progress;
  final total = media.totalUnits;
  if (total != null) return '$progress / $total';
  if (progress == 0) return '0 ${media.unitLabel(l10n)}';
  // Still airing without a known length: "10 / ?".
  return '$progress / ?';
}
