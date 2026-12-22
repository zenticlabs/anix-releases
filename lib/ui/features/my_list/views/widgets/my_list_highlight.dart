import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/highlight_lockup.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_start_button.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_step_button.dart';
import 'package:flutter/material.dart';

/// The list's first title, written straight on the tab's top picture: what to
/// continue, a planned one or a paused one, always laid out the same way.
/// Finishing the title makes its cover hop and offers to score it.
class MyListHighlight extends StatelessWidget {
  const MyListHighlight({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onCoverTap,
    required this.onQuickPlusOne,
    required this.onStart,
    this.onUndoPlusOne,
  });

  final MediaListEntry entry;

  final VoidCallback onTap;
  final VoidCallback onCoverTap;
  final VoidCallback onQuickPlusOne;
  final VoidCallback onStart;

  /// Set while the last +1 can be undone.
  final VoidCallback? onUndoPlusOne;

  String _label(AppLocalizations l10n) => switch (entry.status) {
    MediaListStatus.planning => l10n.highlightPlanned,
    MediaListStatus.paused => l10n.highlightResume,
    MediaListStatus.completed => l10n.highlightFinished,
    _ when !entry.canStep => l10n.highlightCaughtUp,
    _ => l10n.highlightContinue,
  };

  /// Format and year; what comes next takes the year's place.
  TextSpan _facts(AppLocalizations l10n, ColorScheme scheme) {
    final media = entry.media;
    final total = media.totalUnits;
    final isPlanning = entry.status == MediaListStatus.planning;
    final airing = entryAiringStyle(l10n, entry, scheme, isShort: true);
    final hasNews =
        airing != null &&
        (entry.isWaiting || (entry.canStep && media.nextAiringEpisode != null));
    return TextSpan(
      text: [
        media.formatLabel(l10n),
        if (!hasNews && media.seasonYear != null) '${media.seasonYear}',
        if (isPlanning && media.isReleased && total != null)
          '$total ${media.unitLabel(l10n)}',
      ].join(' • '),
      children: [
        if (hasNews) ...[
          const TextSpan(text: ' • '),
          TextSpan(
            text: airing.label,
            style: TextStyle(color: airing.color, fontWeight: airing.weight),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final media = entry.media;
    // Only a title finished a moment ago is still here when completed.
    final isFinished = entry.status == MediaListStatus.completed;

    return HighlightLockup(
      onTap: onTap,
      onLongPress: onCoverTap,
      label: _label(l10n),
      title: media.title.userPreferred,
      cover: _Cover(media: media, isFinished: isFinished, onTap: onCoverTap),
      footer: isFinished
          ? _FinishedActions(
              onRate: entry.score > 0 ? null : onTap,
              onUndo: onUndoPlusOne,
            )
          : _Footer(
              entry: entry,
              facts: _facts(l10n, scheme),
              onQuickPlusOne: onQuickPlusOne,
              onStart: onStart,
              onUndo: onUndoPlusOne,
            ),
    );
  }
}

/// The cover, larger than the cards'. Hops once when [isFinished] turns true.
class _Cover extends StatelessWidget {
  const _Cover({
    required this.media,
    required this.isFinished,
    required this.onTap,
  });

  final Media media;
  final bool isFinished;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: HighlightLockup.bottomGap),
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: isFinished ? 1 : 0),
      duration: isFinished
          ? AppMotion.of(context, AppMotion.finish)
          : Duration.zero,
      curve: Curves.easeOut,
      builder: (context, value, child) {
        final hop = math.sin(math.pi * value);
        return Transform.translate(
          offset: Offset(0, -8 * hop),
          child: Transform.scale(scale: 1 + 0.04 * hop, child: child),
        );
      },
      child: GestureDetector(
        onTap: onTap,
        child: MediaCover(
          imageUrl: media.bestCover,
          coverColorHex: media.coverColorHex,
          width: HighlightLockup.coverSize.width,
          height: HighlightLockup.coverSize.height,
        ),
      ),
    ),
  );
}

/// What to do with the title just finished: score it, unless it has a score,
/// or take the last step back.
class _FinishedActions extends StatelessWidget {
  const _FinishedActions({required this.onRate, required this.onUndo});

  final VoidCallback? onRate;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: Row(
      children: [
        if (onRate != null) ...[
          Flexible(
            child: FilledButton(
              onPressed: onRate,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(context.l10n.giveScore, maxLines: 1),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (onUndo case final undo?)
          if (onRate == null)
            Flexible(child: InlineUndoPill(onTap: undo))
          else
            // Only the icon: scoring is what matters here.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: undo,
              child: SizedBox.square(
                dimension: 48,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InlineUndoPill(onTap: undo, compact: true),
                ),
              ),
            ),
      ],
    ),
  );
}

/// Genres and facts, with the step or Start at the right as on the cards. The
/// undo of the last step takes the place of the texts.
class _Footer extends StatelessWidget {
  const _Footer({
    required this.entry,
    required this.facts,
    required this.onQuickPlusOne,
    required this.onStart,
    required this.onUndo,
  });

  /// Leaves room for the genres beside a count of four digits.
  static const double _maxActionWidth = 150;

  final MediaListEntry entry;
  final TextSpan facts;
  final VoidCallback onQuickPlusOne;
  final VoidCallback onStart;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final genres = entry.media.genres;
    final undo = onUndo;
    final action = switch (entry.status) {
      MediaListStatus.planning => EntryStartButton(onTap: onStart),
      _ when entry.canStep => EntryStepButton(
        key: ValueKey(entry.media.id),
        entry: entry,
        isShort: true,
        isLarge: true,
        onTap: onQuickPlusOne,
      ),
      _ => null,
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.bottomLeft,
              children: [...previous, ?current],
            ),
            child: undo != null
                ? Align(
                    key: const ValueKey('undo'),
                    alignment: Alignment.centerLeft,
                    heightFactor: 1,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: InlineUndoPill(onTap: undo),
                    ),
                  )
                : Padding(
                    key: const ValueKey('facts'),
                    padding: const EdgeInsets.only(top: 5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (genres.isNotEmpty) HighlightGenres(genres),
                        const SizedBox(height: 3),
                        Text.rich(
                          facts,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HighlightGenres.textStyle,
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        if (action != null) ...[
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxActionWidth),
            child: action,
          ),
        ],
      ],
    );
  }
}
