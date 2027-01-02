import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/score_steps.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Gives a score by dragging the viewer's own titles, one for each mark, under
/// this one: it stays in the middle while the others fan out at its sides.
class TitleScoreStrip extends StatefulWidget {
  const TitleScoreStrip({
    super.key,
    required this.entry,
    required this.peers,
    required this.onChanged,
  });

  final MediaListEntry entry;
  final ScorePeers peers;
  final ValueChanged<double> onChanged;

  static const Size size = Size(176, 84);

  /// How far the finger goes from one mark to the next.
  static const double markWidth = 36;

  @override
  State<TitleScoreStrip> createState() => _TitleScoreStripState();
}

class _TitleScoreStripState extends State<TitleScoreStrip>
    with SingleTickerProviderStateMixin {
  static const Size _own = Size(47, 66);
  static const Size _other = Size(33, 46);

  /// How much further each neighbor stands, so that this title hides none.
  static const double _push = 17;

  /// How much of the finger's speed, in marks a second, the strip runs on for.
  static const double _run = 0.12;

  /// The mark in the middle, between two while it moves.
  late final _place = AnimationController.unbounded(
    vsync: this,
    value: _placeOf(widget.entry.score),
  );
  bool _isMoving = false;

  ScoreSteps get _steps => widget.peers.steps;

  double _placeOf(double score) => score / _steps.step;

  @override
  void didUpdateWidget(TitleScoreStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Changed elsewhere: typed, undone or by category.
    if (!_isMoving && oldWidget.entry.score != widget.entry.score) {
      unawaited(_goTo(_placeOf(widget.entry.score)));
    }
  }

  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  Future<void> _goTo(double place) async {
    if (MediaQuery.disableAnimationsOf(context)) {
      _place.value = place;
      return;
    }
    await _place.animateTo(
      place,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  void _give(int mark) {
    if (mark == _steps.markOf(widget.entry.score)) return;
    unawaited(HapticFeedback.selectionClick());
    widget.onChanged(_steps.scoreAt(mark));
  }

  void _drag(DragUpdateDetails details) {
    _place.value = (_place.value - details.delta.dx / TitleScoreStrip.markWidth)
        .clamp(-0.3, _steps.last + 0.3);
    _give(_place.value.round().clamp(0, _steps.last));
  }

  Future<void> _settle(double place) async {
    final mark = place.round().clamp(0, _steps.last);
    _isMoving = true;
    // A score between two marks goes to the one it stops at.
    if (_steps.scoreAt(mark) != widget.entry.score) {
      unawaited(HapticFeedback.selectionClick());
      widget.onChanged(_steps.scoreAt(mark));
    }
    await _goTo(mark.toDouble());
    _isMoving = false;
  }

  void _tap(TapUpDetails details) {
    final marks =
        (details.localPosition.dx - TitleScoreStrip.size.width / 2) /
        (TitleScoreStrip.markWidth + _push);
    if (marks.round() != 0) unawaited(_settle(_place.value + marks.sign));
  }

  void _nudge(int by) =>
      unawaited(_settle((_steps.markOf(widget.entry.score) + by).toDouble()));

  String _said(int mark) =>
      mark == 0 ? context.l10n.noScore : formatOwnScore(_steps.scoreAt(mark));

  @override
  Widget build(BuildContext context) {
    final mark = _steps.markOf(widget.entry.score);
    return Semantics(
      slider: true,
      label: context.l10n.score,
      value: widget.entry.score == 0
          ? context.l10n.noScore
          : formatOwnScore(widget.entry.score),
      increasedValue: mark < _steps.last ? _said(mark + 1) : null,
      decreasedValue: mark > 0 ? _said(mark - 1) : null,
      onIncrease: mark < _steps.last ? () => _nudge(1) : null,
      onDecrease: mark > 0 ? () => _nudge(-1) : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: _tap,
        onHorizontalDragStart: (_) {
          _place.stop();
          _isMoving = true;
        },
        onHorizontalDragUpdate: _drag,
        onHorizontalDragEnd: (details) => _settle(
          _place.value -
              details.velocity.pixelsPerSecond.dx /
                  TitleScoreStrip.markWidth *
                  _run,
        ),
        onHorizontalDragCancel: () => _isMoving = false,
        child: SizedBox.fromSize(
          size: TitleScoreStrip.size,
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _place,
              builder: (context, _) => Stack(
                alignment: Alignment.center,
                children: [
                  for (final mark in _marks) _neighbor(context, mark),
                  _self(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The ones in sight, the closest last.
  List<int> get _marks {
    final place = _place.value;
    return [
      for (var mark = place.floor() - 1; mark <= place.ceil() + 1; mark++)
        if (mark >= 0 && mark <= _steps.last && (mark - place).abs() < 2) mark,
    ]..sort((a, b) => (b - place).abs().compareTo((a - place).abs()));
  }

  Widget _neighbor(BuildContext context, int mark) {
    final away = mark - _place.value;
    final far = away.abs();
    final near = Curves.easeInOut.transform(far.clamp(0, 1));
    // Out of sight under this title, and again past the next one.
    final opacity =
        Curves.easeInOut.transform((far * 1.6).clamp(0, 1)) *
        (far < 1 ? 1 - far * 0.25 : 0.75 * (2 - far));
    final title = widget.peers.byMark[mark]?.first.media;
    return Transform.translate(
      offset: Offset(
        away * TitleScoreStrip.markWidth + away.sign * near * _push,
        5 + far * far * 2.8,
      ),
      child: Transform.rotate(
        angle: away * 7 * math.pi / 180,
        child: Opacity(
          opacity: opacity,
          child: title == null
              ? const _EmptyMark()
              : _cover(context, title, _other, 6),
        ),
      ),
    );
  }

  /// Leans a little with the finger and stands up again on each mark.
  Widget _self(BuildContext context) => Transform.rotate(
    angle: math.sin(_place.value * 2 * math.pi) * -2.5 * math.pi / 180,
    child: AnimatedOpacity(
      opacity: widget.entry.score == 0 ? 0.55 : 1,
      duration: const Duration(milliseconds: 150),
      child: _cover(context, widget.entry.media, _own, 9),
    ),
  );

  Widget _cover(BuildContext context, Media media, Size size, double radius) =>
      SizedBox.fromSize(
        size: size,
        child: MediaCover(
          imageUrl: media.bestCover,
          coverColorHex: media.coverColorHex,
          decodeWidth: MyListRow.decodeWidth(context),
          borderRadius: radius,
          hero: false,
        ),
      );
}

/// A mark no title of the viewer's has.
class _EmptyMark extends StatelessWidget {
  const _EmptyMark();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: ShapeDecoration(
      color: HorizonColors.controlSelected,
      shape: StadiumBorder(),
    ),
    child: SizedBox(width: 4, height: 22),
  );
}
