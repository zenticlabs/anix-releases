import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Small button on a list card. It looks [minHeight] tall but takes taps over
/// at least [touchExtent].
class EntrySubtleActionButton extends StatelessWidget {
  const EntrySubtleActionButton({
    super.key,
    required this.onTap,
    required this.child,
    this.minWidth = 44,
    this.minHeight = 34,
    this.radius = 10,
    this.padding = 11,
  });

  static const double touchExtent = 44;

  final VoidCallback onTap;
  final Widget child;
  final double minWidth;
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
                  minWidth: minWidth,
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

({IconData icon, Color color}) listStatusIconStyle(
  MediaListStatus status,
  ColorScheme scheme,
) => switch (status) {
  MediaListStatus.current => (icon: AppIcons.visible, color: scheme.primary),
  MediaListStatus.completed => (
    icon: AppIcons.check,
    color: const Color(0xFF4ADE80),
  ),
  MediaListStatus.planning => (
    icon: AppIcons.bookmarkFilled,
    color: const Color(0xFFFBBF24),
  ),
  MediaListStatus.paused => (
    icon: AppIcons.pause,
    color: const Color(0xFFF59E0B),
  ),
  MediaListStatus.dropped => (
    icon: AppIcons.close,
    color: const Color(0xFFF87171),
  ),
  MediaListStatus.repeating => (icon: AppIcons.replay, color: scheme.secondary),
};

({String label, Color color, FontWeight weight})? mediaAiringStatusStyle(
  AppLocalizations l10n,
  Media media,
) => switch (media.status) {
  'RELEASING' => (
    label: l10n.releasing,
    color: AppTheme.airingGreen,
    weight: FontWeight.w600,
  ),
  'FINISHED' => (
    label: l10n.finished,
    color: AppTheme.textMuted,
    weight: FontWeight.w500,
  ),
  'NOT_YET_RELEASED' => (
    label: l10n.comingSoon,
    color: const Color(0xFFFBBF24),
    weight: FontWeight.w600,
  ),
  'HIATUS' => (
    label: l10n.hiatus,
    color: const Color(0xFFF59E0B),
    weight: FontWeight.w600,
  ),
  'CANCELLED' => (
    label: l10n.cancelled,
    color: const Color(0xFFF87171),
    weight: FontWeight.w500,
  ),
  _ => null,
};

/// What matters next about an entry being followed: the episodes out and not
/// watched yet, else when the next one airs. Otherwise the airing status.
({String label, Color color, FontWeight weight})? entryAiringStyle(
  AppLocalizations l10n,
  MediaListEntry entry,
  ColorScheme scheme, {
  bool isShort = false,
}) {
  final status = mediaAiringStatusStyle(l10n, entry.media);
  final next = entry.media.nextAiringEpisode;
  if (next == null || status == null || !entry.isFollowed) return status;
  final behind = entry.media.airedEpisodes! - entry.progress;
  if (behind > 0) {
    return (
      label: isShort ? l10n.countToWatch(behind) : l10n.episodesToWatch(behind),
      color: scheme.primary,
      weight: FontWeight.w600,
    );
  }
  final left = next.airingDateTime.difference(DateTime.now());
  if (left.isNegative) return status;
  return (
    label: left.inDays >= 1
        ? l10n.nextEpisodeInDays(left.inDays, next.episode)
        : l10n.nextEpisodeIn(next.episode, next.countdownLabel(l10n)),
    color: status.color,
    weight: FontWeight.w600,
  );
}

/// When a completed title was finished and how often it was seen again, or
/// null without a date.
String? entryFinishedText(BuildContext context, MediaListEntry entry) {
  final date = entry.completedAt;
  if (entry.status != MediaListStatus.completed || date.isEmpty) return null;
  final l10n = context.l10n;
  final locale = Localizations.localeOf(context).toString();
  final when = date.month == null
      ? '${date.year}'
      : DateFormat.yMMM(locale).format(date.toDateTime()!);
  final isManga = entry.media.type == MediaType.manga;
  return [
    isManga ? l10n.readOn(when) : l10n.watchedOn(when),
    if (entry.repeat > 0)
      isManga
          ? l10n.rereadTimes(entry.repeat)
          : l10n.rewatchedTimes(entry.repeat),
  ].join(' • ');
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

String buildEntryProgressText(
  AppLocalizations l10n,
  MediaListEntry entry,
  Media media,
  int? total,
  bool isPlanning,
  bool isCompleted,
) {
  final volSuffix = media.type == MediaType.manga && entry.progressVolumes > 0
      ? l10n.volumesSuffix(entry.progressVolumes)
      : '';

  if (isPlanning && entry.progress == 0) {
    if (total != null) return '$total ${media.unitLabel(l10n)}';
    return media.status == 'NOT_YET_RELEASED'
        ? l10n.premieresSoon
        : '0 ${media.unitLabel(l10n)}';
  }
  if (isCompleted) {
    final count = total ?? entry.progress;
    return count > 0
        ? '$count / $count$volSuffix'
        : '0 ${media.unitLabel(l10n)}$volSuffix';
  }
  return '${entryProgressNumbers(l10n, entry)}$volSuffix';
}

/// The foot of a completed card: when it was finished.
class EntryFinishedLine extends StatelessWidget {
  const EntryFinishedLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 3),
    child: Row(
      children: [
        const Icon(AppIcons.check, size: 15, color: AppTheme.textSecondary),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}
