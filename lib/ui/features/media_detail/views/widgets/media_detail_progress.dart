import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/l10n/media_info_labels.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/filled_star.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_progress_count.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_step_button.dart';
import 'package:flutter/material.dart';

/// Where the viewer is with the title: its list and their score on top, how
/// far they are below, with the one step that comes next beside it.
class MediaDetailProgress extends StatelessWidget {
  const MediaDetailProgress({
    super.key,
    required this.media,
    required this.entry,
    required this.canUndo,
    required this.onPickStatus,
    required this.onSetStatus,
    required this.onRate,
    required this.onStep,
    required this.onUndo,
  });

  final Media media;

  /// Null when it isn't on the viewer's list.
  final MediaListEntry? entry;
  final bool canUndo;

  /// Opens the lists to choose from.
  final VoidCallback onPickStatus;

  /// Moves (or adds) it to one list right away.
  final ValueChanged<MediaListStatus> onSetStatus;
  final VoidCallback onRate;
  final VoidCallback onStep;
  final VoidCallback onUndo;

  bool get _isManga => media.type == MediaType.manga;

  @override
  Widget build(BuildContext context) {
    final entry = this.entry;
    return SolidBlock(
      radius: 18,
      padding: EdgeInsets.fromLTRB(14, entry == null ? 14 : 7, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [if (entry != null) _top(context, entry), _progress(context)],
      ),
    );
  }

  Widget _top(BuildContext context, MediaListEntry entry) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    children: [
      _TopButton(
        onTap: onPickStatus,
        label: entry.status.labelFor(context.l10n, media.type),
        trailing: Icon(
          AppIcons.chevronDown,
          size: 16,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      InlineUndoSwitcher(
        child: canUndo
            ? InlineUndoPill(
                key: const ValueKey('detail_undo'),
                height: 44,
                borderRadius: 14,
                onTap: onUndo,
              )
            : media.isReleased
            ? _scoreButton(context, entry)
            : const SizedBox.shrink(key: ValueKey('detail_no_score')),
      ),
    ],
  );

  /// Its number follows the style picked for scores.
  Widget _scoreButton(BuildContext context, MediaListEntry entry) {
    final text = formatEntryScore(entry.score);
    final score100 = AppScoreBadge.inferScore100(
      entry.score,
      scoreFormat: ScoreScale.format,
    );
    return ValueListenableBuilder(
      key: const ValueKey('detail_score'),
      valueListenable: ScoreStyleController.notifier,
      builder: (context, style, _) {
        final isStyled = entry.score > 0 && style != AppScoreStyle.minimal;
        return _TopButton(
          onTap: onRate,
          leading: isStyled
              ? null
              : FilledStar(
                  share: entry.score > 0 ? score100 / 100 : 1,
                  size: 17.5,
                ),
          label: isStyled
              ? context.l10n.sortYourScore
              : entry.score > 0
              ? context.l10n.mediaYourScore(text)
              : context.l10n.giveScore,
          trailing: isStyled
              ? AppScoreBadge(score100: score100, displayText: text)
              : null,
        );
      },
    );
  }

  Widget _progress(BuildContext context) {
    final note = _note(context);
    final figures = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(fit: BoxFit.scaleDown, child: _headline(context)),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              note,
              style: const TextStyle(
                fontSize: 13,
                height: 1.35,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
      ],
    );
    final step = _step(context);
    if (step == null) return figures;
    // Beside larger text, a button with a name would leave it no room.
    if (step is! EntryStepButton &&
        MediaQuery.textScalerOf(context).scale(10) > 13) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [figures, const SizedBox(height: 12), step],
      );
    }
    return Row(
      children: [
        Expanded(child: figures),
        const SizedBox(width: 14),
        step,
      ],
    );
  }

  Widget _headline(BuildContext context) {
    final l10n = context.l10n;
    final entry = this.entry;
    if (!media.isReleased) {
      return _Figure(media.premiereDate(l10n) ?? media.statusLabel(l10n));
    }
    if (entry != null) {
      return EntryProgressCount(entry: entry);
    }
    final total = media.totalUnits;
    if (total == null) return _Figure(media.statusLabel(l10n));
    return _Figure(
      '$total',
      unit: _isManga ? l10n.chaptersUnit(total) : l10n.episodesUnit(total),
    );
  }

  /// What the number means now: what is left, when it starts or ended.
  String? _note(BuildContext context) {
    final l10n = context.l10n;
    final entry = this.entry;
    if (!media.isReleased) {
      final days = media.daysToPremiere(DateTime.now());
      if (days != null) return l10n.premieresInDays(days);
      return entry == null ? l10n.seriesNotOnList : null;
    }
    if (entry == null) return l10n.seriesNotOnList;
    final volumes = _isManga && entry.progressVolumes > 0
        ? l10n.volumesSuffix(entry.progressVolumes)
        : '';
    return switch (entry.status) {
      MediaListStatus.planning when entry.progress == 0 => l10n.mediaNotStarted,
      MediaListStatus.completed => _finished(l10n, entry),
      _ => switch (entryNextLabel(l10n, entry)) {
        final next? => '$next$volumes',
        null when MediaListQuery.remaining(entry) == 0 => _seenAll(l10n),
        null => null,
      },
    };
  }

  String _seenAll(AppLocalizations l10n) =>
      _isManga ? l10n.mediaReadAll : l10n.mediaWatchedAll;

  String _finished(AppLocalizations l10n, MediaListEntry entry) {
    final date = fuzzyDateLabel(l10n, entry.completedAt);
    return [
      if (date == null) _seenAll(l10n) else l10n.mediaFinishedOn(date),
      if (entry.repeat > 0)
        _isManga
            ? l10n.rereadTimes(entry.repeat)
            : l10n.rewatchedTimes(entry.repeat),
    ].join(' • ');
  }

  Widget? _step(BuildContext context) {
    final l10n = context.l10n;
    final entry = this.entry;
    if (entry == null) {
      return media.isReleased
          ? _StepButton(
              onTap: onPickStatus,
              icon: AppIcons.add,
              label: l10n.mediaAdd,
            )
          : _StepButton(
              onTap: () => onSetStatus(MediaListStatus.planning),
              icon: AppIcons.bookmarkOutline,
              label: _isManga ? l10n.mediaWantToRead : l10n.mediaWantToWatch,
            );
    }
    if (!media.isReleased) return null;
    return switch (entry.status) {
      MediaListStatus.planning => _StepButton(
        onTap: () => onSetStatus(MediaListStatus.current),
        icon: AppIcons.play,
        label: l10n.start,
      ),
      MediaListStatus.completed => _StepButton(
        onTap: () => onSetStatus(MediaListStatus.repeating),
        icon: AppIcons.replay,
        label: _isManga ? l10n.mediaReread : l10n.mediaRewatch,
        isQuiet: true,
      ),
      _ => EntryStepButton(entry: entry, onTap: entry.canStep ? onStep : null),
    };
  }
}

/// Big and plain, with what it counts smaller beside it.
class _Figure extends StatelessWidget {
  const _Figure(this.text, {this.unit});

  final String text;
  final String? unit;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: text,
      style: TextStyle(
        fontSize: unit == null ? 21 : 28,
        fontWeight: unit == null ? FontWeight.w700 : FontWeight.w800,
        letterSpacing: -0.4,
        color: AppTheme.textPrimary,
        fontFeatures: AppTheme.tabularFigures,
      ),
      children: [
        if (unit case final unit?)
          TextSpan(
            text: ' $unit',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
              color: AppTheme.textSecondary,
            ),
          ),
      ],
    ),
    maxLines: 1,
  );
}

/// The list or the score: words that open their sheet.
class _TopButton extends StatelessWidget {
  const _TopButton({
    required this.onTap,
    required this.label,
    this.leading,
    this.trailing,
  });

  final VoidCallback onTap;
  final String label;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            ?leading,
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    ),
  );
}

/// The one thing to do next, in words.
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.onTap,
    required this.icon,
    required this.label,
    this.isQuiet = false,
  });

  final VoidCallback onTap;
  final IconData icon;
  final String label;

  /// There is nothing left to do: it may, but needn't, be tapped.
  final bool isQuiet;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return FilledButton.icon(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: isQuiet ? accent.withValues(alpha: 0.18) : accent,
        foregroundColor: isQuiet
            ? AppTheme.textPrimary
            : DynamicColorUtils.contrastText(accent),
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 17),
        shape: const StadiumBorder(),
      ),
      icon: Icon(icon, size: 17),
      label: Text(
        label,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}
