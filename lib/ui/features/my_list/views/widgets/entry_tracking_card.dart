import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/balanced_text.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_progress_count.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_start_button.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_step_button.dart';
import 'package:flutter/material.dart';

class EntryTrackingCard extends StatelessWidget {
  const EntryTrackingCard({
    super.key,
    required this.entry,
    required this.onTap,
    this.onCoverTap,
    required this.onEdit,
    required this.onQuickPlusOne,
    required this.onStart,
    this.onUndoPlusOne,
    this.showListStatusBadge = false,
  });

  final MediaListEntry entry;
  final VoidCallback onTap;
  final VoidCallback? onCoverTap;
  final VoidCallback onEdit;
  final VoidCallback onQuickPlusOne;
  final VoidCallback onStart;
  final VoidCallback? onUndoPlusOne;
  final bool showListStatusBadge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final media = entry.media;
    final accent = scheme.primary;

    final isPlanning = entry.status == MediaListStatus.planning;
    final isCompleted = entry.status == MediaListStatus.completed;
    // Nothing to mark or start: a lower card, without the progress row. A
    // caught-up title keeps it, with the plus dimmed until the next episode.
    final isSettled = isCompleted || !media.isReleased;

    final hasNotes = entry.notes != null && entry.notes!.trim().isNotEmpty;
    final finishedText = entryFinishedText(context, entry);
    final genresText = media.genres.take(3).join('  ');
    final baseMetaText = [
      media.formatLabel(context.l10n),
      if (media.seasonYear != null) '${media.seasonYear}',
    ].join(' • ');
    // Most titles are over: only what is still to come is worth a word.
    final airingStyle = media.status == 'FINISHED'
        ? null
        : entryAiringStyle(context.l10n, entry, scheme);
    final showsRepeat = entry.repeat > 0 && finishedText == null;
    final listStatusStyle = listStatusIconStyle(entry.status, scheme);

    return DecoratedBox(
      decoration: AppTheme.coverCardDecoration(radius: 20),
      child: Material(
        type: MaterialType.transparency,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: isSettled ? 104 : 132),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 90,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Positioned, so the image's own shape never sets the
                      // card's height.
                      Positioned.fill(
                        child: MediaCover(
                          imageUrl: media.bestCover,
                          coverColorHex: media.coverColorHex,
                          borderRadius: 0,
                        ),
                      ),
                      Positioned.fill(
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(onTap: onCoverTap ?? onTap),
                        ),
                      ),
                      if (showListStatusBadge)
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Tooltip(
                            message: entry.status.labelFor(
                              context.l10n,
                              media.type,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(4.5),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                listStatusStyle.icon,
                                size: 13,
                                color: listStatusStyle.color,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: onTap,
                      onLongPress: onCoverTap ?? onEdit,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(13, 11, 11, 9),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                                        media.title.userPreferred,
                                        maxLines: 2,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          height: 1.2,
                                          color: AppTheme.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (entry.score > 0 || showsRepeat) ...[
                                      const SizedBox(width: 8),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (showsRepeat)
                                            Container(
                                              margin: EdgeInsets.only(
                                                right: entry.score > 0 ? 5 : 0,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: scheme.secondary
                                                    .withValues(alpha: 0.14),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                '${entry.repeat}x',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w800,
                                                  color: scheme.secondary,
                                                  fontFeatures:
                                                      AppTheme.tabularFigures,
                                                ),
                                              ),
                                            ),
                                          if (entry.score > 0)
                                            AppScoreBadge(
                                              score100:
                                                  AppScoreBadge.inferScore100(
                                                    entry.score,
                                                    scoreFormat:
                                                        ScoreScale.format,
                                                  ),
                                              displayText: formatEntryScore(
                                                entry.score,
                                              ),
                                              emphasizeMinimal: true,
                                            ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                                if (genresText.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    genresText,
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
                                Wrap(
                                  spacing: 7,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text.rich(
                                      TextSpan(
                                        text: baseMetaText,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: AppTheme.textSecondary,
                                        ),
                                        children: [
                                          if (airingStyle != null) ...[
                                            const TextSpan(text: ' • '),
                                            TextSpan(
                                              text: airingStyle.label,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: airingStyle.weight,
                                                color: airingStyle.color,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (hasNotes)
                                      const Icon(
                                        AppIcons.note,
                                        size: 13.5,
                                        color: AppTheme.textMuted,
                                      ),
                                    if (entry.isPrivate)
                                      const Icon(
                                        AppIcons.lock,
                                        size: 13,
                                        color: AppTheme.textMuted,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            if (finishedText != null && onUndoPlusOne == null)
                              _FinishedLine(text: finishedText)
                            else if (!isSettled || onUndoPlusOne != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      InlineUndoSwitcher(
                                        child: onUndoPlusOne != null
                                            ? Padding(
                                                key: const ValueKey('undo'),
                                                padding: const EdgeInsets.only(
                                                  right: 6,
                                                ),
                                                child: InlineUndoPill(
                                                  height: 34,
                                                  onTap: onUndoPlusOne!,
                                                  accentColor: accent,
                                                ),
                                              )
                                            : const SizedBox.shrink(
                                                key: ValueKey('undo_empty'),
                                              ),
                                      ),
                                      Expanded(
                                        child: Align(
                                          alignment: isPlanning
                                              ? Alignment.centerLeft
                                              : Alignment.centerRight,
                                          child:
                                              !isPlanning &&
                                                  (entry.canStep ||
                                                      entry.isCaughtUp)
                                              ? EntryStepButton(
                                                  entry: entry,
                                                  onTap: entry.canStep
                                                      ? onQuickPlusOne
                                                      : null,
                                                )
                                              : EntryProgressCount(
                                                  entry: entry,
                                                ),
                                        ),
                                      ),
                                      if (isPlanning && media.isReleased) ...[
                                        const SizedBox(width: 8),
                                        EntryStartButton(onTap: onStart),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The foot of a completed card: when it was finished.
class _FinishedLine extends StatelessWidget {
  const _FinishedLine({required this.text});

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
