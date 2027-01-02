import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/features/my_list/view_models/planned_additions.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_frame.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_look.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_part.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_step_button.dart';
import 'package:anix/ui/features/my_list/views/widgets/slice_flight.dart';
import 'package:flutter/material.dart';

/// A series in the list, and what opens under the whole line it is in when
/// that is not its own.
typedef MyListSeriesPieces = ({Widget row, Widget? below});

/// Between a series' cover and its titles, which open somewhere else.
class SeriesLink {
  SeriesLink({bool isOpen = false})
    : opening = ValueNotifier((isClosed: !isOpen, turn: isOpen ? 1 : 0));

  /// Covers in the series' cover: the first and up to two spines.
  static const int maxSlices = 3;

  final List<GlobalKey> slices = [
    for (var i = 0; i < maxSlices; i++) GlobalKey(),
  ];

  /// Whether nothing of it is open, and how far the arrow has turned.
  final ValueNotifier<({bool isClosed, double turn})> opening;

  void dispose() => opening.dispose();
}

/// All the titles of a series, which open out of the slices of its cover
/// ([link]). Nothing while it is closed.
class MyListSeriesOpening extends StatefulWidget {
  const MyListSeriesOpening({
    super.key,
    required this.group,
    required this.planned,
    required this.link,
    required this.isOpen,
    this.layout = ListViewMode.list,
    this.heading,
    required this.onEdit,
    required this.onOpenDetails,
    required this.onPlan,
    required this.onUndoPlan,
  });

  final SeriesGroup group;
  final PlannedAdditions planned;
  final SeriesLink link;
  final bool isOpen;
  final ListViewMode layout;

  /// Over the titles, where the series is not right above them.
  final Widget? heading;
  final ValueChanged<MediaListEntry> onEdit;
  final ValueChanged<Media> onOpenDetails;
  final ValueChanged<Media> onPlan;
  final ValueChanged<int> onUndoPlan;

  @override
  State<MyListSeriesOpening> createState() => _MyListSeriesOpeningState();
}

class _MyListSeriesOpeningState extends State<MyListSeriesOpening>
    with SingleTickerProviderStateMixin {
  static const _closing = 285.0;
  static const _curve = MyListStepButton.curve;

  /// Titles after this one come in together with it.
  static const _lastTurn = 7;

  final _parts = GlobalKey();

  late final _open =
      AnimationController(vsync: this, value: widget.isOpen ? 1 : 0)
        ..addListener(_tick)
        ..addStatusListener((_) => _tick());

  /// Which of the two motions is under way. One turned back halfway goes back
  /// as it came.
  bool _isLeaving = false;

  /// Where the list goes so that what opens is in sight.
  ({ScrollPosition position, double from, double by})? _scroll;

  SeriesGroup get _group => widget.group;

  double get _opening {
    final turns = math.min(_group.parts.length - 1, _lastTurn);
    return math.max(400.0 + 25 * turns, 390.0 + 35 * turns);
  }

  @override
  void didUpdateWidget(MyListSeriesOpening oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen == oldWidget.isOpen) return;
    final isStill = MediaQuery.disableAnimationsOf(context);
    Duration time(double ms) =>
        isStill ? Duration.zero : Duration(microseconds: (ms * 1000).round());
    _open
      ..duration = time(_opening)
      ..reverseDuration = time(_closing);
    _scroll = null;
    // The cover hears of it, and it is built elsewhere.
    WidgetsBinding.instance.addPostFrameCallback((_) => _turn());
  }

  void _turn() {
    if (!mounted) return;
    if (widget.isOpen) {
      if (_open.isDismissed) _isLeaving = false;
      unawaited(_open.forward());
      _bringUp();
    } else {
      if (_open.isCompleted) _isLeaving = true;
      unawaited(_open.reverse());
    }
  }

  void _tick() {
    widget.link.opening.value = (
      isClosed: _open.isDismissed,
      turn: _at(0, 280, 280),
    );
    _follow();
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  /// How far something is that takes [length] ms from [start] as the series
  /// opens, and goes in the first [leave] ms as it closes.
  double _at(double start, double length, double leave) => _isLeaving
      ? 1 -
            _curve.transform(
              ((1 - _open.value) * _closing / leave).clamp(0.0, 1.0),
            )
      : _curve.transform(
          ((_open.value * _opening - start) / length).clamp(0.0, 1.0),
        );

  /// Titles that would open past the end of the screen come up, but never so
  /// much that the series' own row leaves.
  void _bringUp() {
    final parts = _parts.currentContext?.findRenderObject();
    final row = widget.link.slices.first.currentContext?.findRenderObject();
    final list = Scrollable.maybeOf(context);
    final view = list?.context.findRenderObject();
    if (parts is! RenderBox || row is! RenderBox || view is! RenderBox) return;
    final top = view.localToGlobal(Offset.zero).dy;
    final past =
        parts.localToGlobal(Offset(0, parts.size.height)).dy -
        (top + view.size.height);
    final room =
        row.localToGlobal(Offset.zero).dy - top - MyListUnderTabs.room - 14;
    final by = math.min(past, room);
    if (by <= 4) return;
    final position = list!.position;
    _scroll = (position: position, from: position.pixels, by: by);
    if (_open.isCompleted) _follow();
  }

  void _follow() {
    final scroll = _scroll;
    if (scroll == null) return;
    // A finger on the list takes over.
    if (scroll.position.isScrollingNotifier.value) {
      _scroll = null;
      return;
    }
    scroll.position.jumpTo(
      math.min(
        scroll.from + scroll.by * _at(0, 380, 280),
        scroll.position.maxScrollExtent,
      ),
    );
    if (!_open.isCompleted) return;
    _scroll = null;
    // The list only now has all of its new height.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final position = scroll.position;
      if (!mounted || position.isScrollingNotifier.value) return;
      position.jumpTo(
        math.min(scroll.from + scroll.by, position.maxScrollExtent),
      );
    });
  }

  /// Where [part] is on the viewer's list as they see it.
  MediaListEntry? _entryOf(SeriesPart part) =>
      widget.planned.isLeaving(part.media.id) ? null : part.entry;

  bool _isMissing(SeriesPart part) =>
      _entryOf(part) == null && !widget.planned.isAdded(part.media.id);

  /// Between the series and its titles, or the next one in the list.
  double get _gap {
    final gap = widget.layout.hasCards ? widget.layout.rowGap : 0.0;
    return gap - math.min(gap, 6) * _at(0, 380, 280);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _open,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: _gap),
        if (widget.isOpen || !_open.isDismissed)
          ClipRect(
            // Covers come from the row above.
            clipper: const _BelowOnly(),
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: _at(0, 380, 280),
              child: Column(
                key: _parts,
                children: [
                  if (widget.heading case final heading?)
                    Opacity(opacity: _at(130, 260, 110), child: heading),
                  for (final (i, part) in _group.parts.indexed) _part(i, part),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  Widget _part(int index, SeriesPart part) {
    final id = part.media.id;
    final entry = _entryOf(part);
    final turn = math.min(index, _lastTurn);
    final slice = _group.completed.indexOf(part);
    final words = _at(130 + 35.0 * turn, 260, 110);
    return MyListSeriesPart(
      key: ValueKey(id),
      part: part,
      entry: entry,
      layout: widget.layout,
      aroundCover: (cover) => slice < 0
          ? Opacity(opacity: _at(200, 260, 110), child: cover)
          : SliceFlight(
              // The ones that did not fit leave from the last slice.
              slice:
                  widget.link.slices[math.min(
                    slice,
                    math.min(_group.completed.length, SeriesLink.maxSlices) - 1,
                  )],
              progress: _at(25.0 * turn, 400, 260),
              child: cover,
            ),
      aroundWords: (child) => Opacity(
        opacity: words,
        child: Transform.translate(
          offset: Offset(_isLeaving ? 0 : -8 * (1 - words), 0),
          child: child,
        ),
      ),
      onTap: () => entry == null
          ? widget.onOpenDetails(part.media)
          : widget.onEdit(entry),
      onOpenDetails: () => widget.onOpenDetails(part.media),
      onPlan: _isMissing(part) ? () => widget.onPlan(part.media) : null,
      onUndo: widget.planned.isAdded(id) ? () => widget.onUndoPlan(id) : null,
    );
  }
}

class _BelowOnly extends CustomClipper<Rect> {
  const _BelowOnly();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, -400, size.width, size.height);

  @override
  bool shouldReclip(_BelowOnly oldClipper) => false;
}
