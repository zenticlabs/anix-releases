import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/view_models/list_move.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_cell.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_cell_fact.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_follow.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_look.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_press.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row_line.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_short_name.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_step_button.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_texts.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_undo_pill.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Where a row's cover and button are on the screen, for what flies from them.
typedef MyListSpots = ({GlobalKey cover, GlobalKey button});

/// A title of the list, straight on the page: its cover, name and
/// a line or two, and the button that marks the next episode or starts it.
class MyListRow extends StatefulWidget {
  const MyListRow({
    super.key,
    required this.entry,
    this.layout = ListViewMode.list,
    this.move,
    this.isLarge = false,
    this.isBestPick = false,
    this.canUndo = false,
    required this.onTap,
    required this.onOpenDetails,
    required this.onStep,
    required this.onStart,
    required this.onUndo,
  });

  final MediaListEntry entry;

  /// In the grid it is a cover, which its line gives a width.
  final ListViewMode layout;

  /// The title is on its way to another list.
  final ListMove? move;

  /// The first one, to go on from.
  final bool isLarge;

  /// The planned title suggested for today.
  final bool isBestPick;
  final bool canUndo;
  final void Function(MyListSpots spots) onTap;
  final VoidCallback onOpenDetails;
  final void Function(MyListSpots spots) onStep;
  final void Function(MyListSpots spots) onStart;
  final VoidCallback onUndo;

  /// The size covers are decoded at, the same in every place that shows one.
  static int decodeWidth(BuildContext context) =>
      (largeCover.width * MediaQuery.devicePixelRatioOf(context)).ceil();

  static const Size largeCover = Size(100, 140);
  static const Size cover = Size(66, 92);
  static const double coverRadius = 11;
  static const TextStyle nameStyle = TextStyle(
    fontSize: 16.5,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.25,
    color: HorizonColors.text,
  );

  @override
  State<MyListRow> createState() => _MyListRowState();
}

class _MyListRowState extends State<MyListRow>
    with SingleTickerProviderStateMixin {
  final MyListSpots _spots = (cover: GlobalKey(), button: GlobalKey());
  final _undoKey = GlobalKey();
  bool _isPressed = false;
  bool _isButtonPressed = false;
  Offset? _down;
  int _turns = 0;
  int _taps = 0;

  /// 0 while the row is there, 1 once it has closed.
  late final _closing = AnimationController(
    vsync: this,
    duration: ListMoves.closeTime,
  );
  late final _gone = CurvedAnimation(
    parent: _closing,
    curve: const Interval(0, 0.48, curve: MyListStepButton.curve),
  );
  late final _height = CurvedAnimation(
    parent: _closing,
    curve: const Interval(0.48, 1, curve: MyListStepButton.curve),
  );

  /// What the row tells of its title's way out: nothing while it is held.
  ListMove? get _move =>
      widget.move?.stage == ListMoveStage.held ? null : widget.move;

  bool get _isCell => widget.layout == ListViewMode.grid && !widget.isLarge;
  bool get _isCompact =>
      widget.layout == ListViewMode.compact && !widget.isLarge;

  /// Of the row, or of the large one over the grid.
  ListViewMode get _look => _isCompact ? widget.layout : ListViewMode.list;

  bool get _isPlay =>
      widget.entry.status == MediaListStatus.planning ||
      widget.entry.status == MediaListStatus.paused ||
      (_move != null && !_move!.isFinish);

  bool get _hasButton {
    final move = _move;
    if (move != null && move.isFinish) return true;
    final status = (move?.before ?? widget.entry).status;
    return status != MediaListStatus.completed &&
        status != MediaListStatus.dropped;
  }

  bool get _canTapButton {
    if (widget.move != null) return false;
    return _isPlay ? widget.entry.media.isReleased : widget.entry.canStep;
  }

  Widget? _built;
  Object? _shown;

  @override
  void setState(VoidCallback fn) {
    _built = null;
    super.setState(fn);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _built = null;
  }

  @override
  void didUpdateWidget(MyListRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.move?.stage == ListMoveStage.closing) {
      if (_closing.isDismissed) unawaited(_closing.forward());
    } else if (_closing.value > 0) {
      _closing.value = 0;
    }
  }

  @override
  void dispose() {
    _gone.dispose();
    _height.dispose();
    _closing.dispose();
    super.dispose();
  }

  /// Only for a title with a known end.
  double? get _progress =>
      widget.entry.media.totalUnits == null ? null : widget.entry.progressRatio;

  void _press(PointerDownEvent event) {
    _down = event.position;
    setState(() => _isPressed = true);
  }

  /// A finger that scrolls lets the row go.
  void _drag(PointerMoveEvent event) {
    final down = _down;
    if (down != null && (event.position - down).distance > kTouchSlop / 2) {
      _release();
    }
  }

  void _release() {
    _down = null;
    if (_isPressed) setState(() => _isPressed = false);
  }

  void _tapButton() {
    if (!_canTapButton) return;
    unawaited(HapticFeedback.lightImpact());
    final starts = _isPlay;
    setState(() {
      _taps++;
      if (!starts) _turns++;
    });
    (starts ? widget.onStart : widget.onStep)(_spots);
  }

  void _tap(TapUpDetails details) {
    if (widget.canUndo &&
        MyListUndoPill.isHit(_undoKey, details.globalPosition)) {
      return _undo();
    }
    if (widget.move == null) widget.onTap(_spots);
  }

  void _undo() {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _turns--);
    widget.onUndo();
  }

  /// The list tells of a change in any of its titles: a row that shows the
  /// same as before gives back what it built, or marking one episode would
  /// build every row on the screen.
  @override
  Widget build(BuildContext context) {
    final shown = (
      widget.entry,
      widget.layout,
      widget.move,
      widget.isLarge,
      widget.isBestPick,
      widget.canUndo,
      ScoreScale.notifier.value,
      // What airs in some days, and what already can be marked.
      DateTime.now().millisecondsSinceEpoch ~/ Duration.millisecondsPerMinute,
    );
    if (_built case final built? when shown == _shown) return built;
    _shown = shown;
    return _built = _build(context);
  }

  Widget _build(BuildContext context) {
    final move = _move;
    final isStill = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _closing,
      builder: (context, child) {
        // The same widgets around it all the time: with others, the row would
        // start over as it closes.
        // A cover leaves its place to the next ones, which slide there.
        final gone = _isCell
            ? MyListStepButton.curve.transform(_closing.value)
            : _gone.value;
        return ClipRect(
          clipBehavior: _closing.isDismissed ? Clip.none : Clip.hardEdge,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: _isCell ? 1 : 1 - _height.value,
            child: Opacity(
              opacity: 1 - gone,
              child: Transform.translate(
                offset: Offset(isStill || _isCell ? 0 : 24 * gone, 0),
                child: Transform.scale(scale: 1 - 0.05 * gone, child: child),
              ),
            ),
          ),
        );
      },
      child: IgnorePointer(
        ignoring: move != null && move.stage != ListMoveStage.waiting,
        child: Padding(
          padding: _isCell
              ? EdgeInsets.zero
              : EdgeInsets.only(
                  left: 20,
                  bottom: widget.isLarge ? 26 : _look.rowGap,
                ),
          child: Listener(
            onPointerDown: _press,
            onPointerMove: _drag,
            onPointerUp: (_) => _release(),
            onPointerCancel: (_) => _release(),
            child: AnimatedScale(
              scale: _isPressed ? MyListPress.scale : 1,
              duration: AppMotion.of(
                context,
                const Duration(milliseconds: 140),
              ),
              curve: MyListStepButton.curve,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: _tap,
                child: _isCell ? _cell(context) : _content(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final move = _move;
    final hasLeft = move != null && move.stage != ListMoveStage.waiting;
    return Row(
      children: [
        Visibility.maintain(
          visible: !hasLeft || move.stage == ListMoveStage.closing && _isCalm,
          child: _cover(context),
        ),
        SizedBox(width: _isCompact ? 15 : 16),
        Expanded(
          child: AnimatedOpacity(
            // A started title's words go as its cover takes off.
            opacity: hasLeft && !move.isFinish ? 0 : 1,
            duration: AppMotion.of(context, const Duration(milliseconds: 220)),
            child: _texts(context),
          ),
        ),
        if (_hasButton)
          _button(
            context,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: _step(context),
            ),
          )
        else
          const SizedBox(width: 20),
      ],
    );
  }

  Widget _cell(BuildContext context) {
    final move = _move;
    final media = widget.entry.media;
    final hasLeft = move != null && move.stage != ListMoveStage.waiting;
    // While it can be undone, one tap too many is not one on the cover.
    final hasFoot =
        _hasButton && (_canTapButton || widget.move != null || widget.canUndo);
    return MyListCell(
      cover: KeyedSubtree(
        key: _spots.cover,
        child: MediaCover(
          imageUrl: media.bestCover,
          coverColorHex: media.coverColorHex,
          decodeWidth: MyListRow.decodeWidth(context),
          borderRadius: MyListGridLook.radius,
        ),
      ),
      fact: MyListCellFact(entry: widget.entry, move: move),
      name: media.title.userPreferred,
      isCoverGone: hasLeft && !(move.stage == ListMoveStage.closing && _isCalm),
      isNameGone: hasLeft && !move.isFinish,
      onUndo: widget.canUndo ? _undo : null,
      foot: hasFoot
          ? _button(
              context,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(right: -7, bottom: -8, child: _step(context)),
                ],
              ),
            )
          : null,
    );
  }

  bool get _isCalm => MediaQuery.disableAnimationsOf(context);

  Widget _cover(BuildContext context) {
    final media = widget.entry.media;
    final size = widget.isLarge ? MyListRow.largeCover : _look.rowCover;
    return Semantics(
      button: true,
      label: media.title.userPreferred,
      child: GestureDetector(
        onTap: () => widget.onOpenDetails(),
        child: AnimatedContainer(
          key: _spots.cover,
          width: size.width,
          height: size.height,
          duration: MyListFollow.maybeOf(context)?.isTraveling ?? false
              ? Duration.zero
              : AppMotion.of(context, const Duration(milliseconds: 300)),
          curve: MyListStepButton.curve,
          child: MyListFollow.cover(
            child: MediaCover(
              imageUrl: media.bestCover,
              coverColorHex: media.coverColorHex,
              decodeWidth: MyListRow.decodeWidth(context),
              borderRadius: widget.isLarge ? 14 : _look.rowCoverRadius,
            ),
          ),
        ),
      ),
    );
  }

  /// The place that marks the next episode or starts the title.
  Widget _button(BuildContext context, {required Widget child}) {
    final canTap = _canTapButton;
    return Semantics(
      button: true,
      enabled: canTap,
      label: _isPlay
          ? context.l10n.start
          : widget.entry.media.type == MediaType.manga
          ? context.l10n.markNextChapter
          : context.l10n.markNextEpisode,
      onTap: canTap ? _tapButton : null,
      child: Listener(
        onPointerDown: (_) => setState(() => _isButtonPressed = canTap),
        onPointerUp: (_) => setState(() => _isButtonPressed = false),
        onPointerCancel: (_) => setState(() => _isButtonPressed = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          // A tap on a button with nothing to do is not one on the row.
          onTap: _tapButton,
          child: child,
        ),
      ),
    );
  }

  Widget _step(BuildContext context) {
    final move = _move;
    final hasLeft = move != null && move.stage != ListMoveStage.waiting;
    return Opacity(
      opacity: hasLeft && !move.isFinish ? 0 : 1,
      child: MyListStepButton(
        key: _spots.button,
        isPlay: _isPlay,
        isFirst: widget.isLarge,
        progress: _progress,
        isPressed: _isButtonPressed && _isPressed,
        turns: _turns,
        taps: _taps,
        isDim: !_canTapButton && widget.move == null,
        isFinished: move?.isFinish ?? false,
        isCrossGone: hasLeft && !_isCalm,
        isBare: _isCell,
        scale: _isCell || _isCompact ? 0.83 : 1,
      ),
    );
  }

  Widget _texts(BuildContext context) {
    final third = _move != null
        ? null
        : myListThird(
            context,
            widget.entry,
            isShort: _isCompact,
            isLarge: widget.isLarge,
            isBestPick: widget.isBestPick,
          );
    final name = widget.entry.media.title.userPreferred;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          // The name breaks where it does beside a button.
          padding: EdgeInsets.only(right: _hasButton ? 0 : 36),
          child: _isCompact
              ? MyListShortName(
                  name,
                  style: MyListRow.nameStyle.copyWith(
                    fontSize: _look.rowNameSize,
                  ),
                )
              : Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: widget.isLarge
                      ? MyListRow.nameStyle.copyWith(fontSize: 20)
                      : MyListRow.nameStyle,
                ),
        ),
        SizedBox(height: _isCompact ? 3 : 4.6),
        MyListRowLine(
          entry: widget.entry,
          move: _move,
          isShort: _isCompact,
          after: _isCompact ? third : null,
          undoKey: _undoKey,
          onUndo: widget.canUndo ? _undo : null,
        ),
        if (third != null && !_isCompact) ...[
          const SizedBox(height: 3),
          Text(
            third.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: MyListRowLine.style.copyWith(
              color: third.color,
              fontWeight: third.isStrong ? FontWeight.w600 : null,
            ),
          ),
        ],
      ],
    );
  }
}
