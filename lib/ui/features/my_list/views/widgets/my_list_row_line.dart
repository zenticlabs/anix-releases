import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/view_models/list_move.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_progress_words.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_step_button.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_texts.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_undo_pill.dart';
import 'package:flutter/material.dart';

/// The line under a title's name: the viewer's score and how far they are.
/// While what was marked can be taken back, "Undo" shows and the score gives
/// its place.
class MyListRowLine extends StatelessWidget {
  const MyListRowLine({
    super.key,
    required this.entry,
    this.move,
    this.words,
    this.isShort = false,
    this.after,
    this.undoKey,
    this.onUndo,
  });

  final MediaListEntry entry;

  /// In place of how far they are.
  final String? words;
  final ListMove? move;

  /// Smaller, and "5 of 12" without its word.
  final bool isShort;

  /// One more thing at its end, which "Undo" takes the place of.
  final ({String text, Color color, bool isStrong})? after;
  final Key? undoKey;
  final VoidCallback? onUndo;

  static const TextStyle style = TextStyle(
    fontSize: 13.5,
    height: 1.35,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    color: HorizonColors.textSoft,
    fontFeatures: AppTheme.tabularFigures,
  );

  TextStyle get _style => isShort ? style.copyWith(fontSize: 13) : style;

  @override
  Widget build(BuildContext context) {
    final time = AppMotion.of(context, const Duration(milliseconds: 240));
    final onUndo = this.onUndo;
    // A long line in large type shrinks instead of losing its end.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (entry.score > 0)
            TweenAnimationBuilder<double>(
              tween: Tween(end: onUndo == null ? 1 : 0),
              duration: time,
              curve: MyListStepButton.curve,
              builder: (context, shown, child) => ClipRect(
                child: Align(
                  alignment: Alignment.centerRight,
                  widthFactor: shown,
                  child: Opacity(opacity: shown.clamp(0, 1), child: child),
                ),
              ),
              child: _score(),
            ),
          AnimatedSwitcher(
            duration: AppMotion.of(context, const Duration(milliseconds: 190)),
            switchInCurve: Curves.easeOut,
            switchOutCurve: const Interval(0.9, 1),
            layoutBuilder: (current, previous) => current ?? const SizedBox(),
            child: _words(context),
          ),
          if (after case final after? when onUndo == null && move == null)
            Text.rich(
              TextSpan(
                children: [
                  dot,
                  TextSpan(
                    text: after.text,
                    style: TextStyle(
                      color: after.color,
                      fontWeight: after.isStrong ? FontWeight.w600 : null,
                    ),
                  ),
                ],
              ),
              style: _style,
            ),
          if (onUndo != null)
            MyListUndoPill(
              key: const ValueKey('undo'),
              boxKey: undoKey,
              onUndo,
            ),
        ],
      ),
    );
  }

  /// Between two things a line says.
  static const dot = TextSpan(
    text: '   •   ',
    style: TextStyle(color: HorizonColors.separator),
  );

  /// [words] with each of its dots drawn as [dot].
  static TextSpan dotted(String words) => TextSpan(
    children: [
      for (final (i, part) in words.split('•').indexed) ...[
        if (i > 0) dot,
        TextSpan(text: part.trim()),
      ],
    ],
  );

  Widget _score() => Row(
    children: [
      Icon(AppIcons.star, size: isShort ? 14 : 15, color: HorizonColors.star),
      const SizedBox(width: 4),
      Text(
        formatOwnScore(entry.score),
        style: _style.copyWith(
          color: HorizonColors.text,
          fontWeight: FontWeight.w600,
        ),
      ),
      Text.rich(dot, style: _style),
    ],
  );

  Widget _words(BuildContext context) {
    final l10n = context.l10n;
    final move = this.move;
    if (move != null && !move.isFinish) {
      return Text(l10n.listStarted, key: const ValueKey('move'), style: _style);
    }
    if (words ?? myListStopped(l10n, entry) case final words?) {
      return Text.rich(dotted(words), maxLines: 1, style: _style);
    }
    final progress = switch (entry.status) {
      MediaListStatus.planning => null,
      MediaListStatus.completed when move == null => null,
      _ => myListProgress(l10n, entry, isShort: isShort),
    };
    if (progress == null) {
      return Text.rich(
        dotted(myListAmount(l10n, entry)),
        key: const ValueKey('amount'),
        maxLines: 1,
        style: _style,
      );
    }
    return MyListProgressWords(
      entry: entry,
      progress: progress,
      style: _style,
      isFinished: move != null,
      key: const ValueKey('progress'),
    );
  }
}
