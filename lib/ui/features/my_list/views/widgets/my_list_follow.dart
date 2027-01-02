import 'dart:math' as math;

import 'package:anix/domain/utils/moved_items.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/utils/list_filtering.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_travel.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lets the eye follow the list when its order or its filters
/// change: it goes back to its top, the titles that were near slide to their
/// places and the others come up in theirs. Each title in it is a [MyListFollow.row].
class MyListFollow extends StatefulWidget {
  const MyListFollow({
    super.key,
    required this.list,
    this.moves = 0,
    this.order = const [],
    required this.child,
  });

  /// The one around [context], to go to one of its titles.
  static MyListFollowState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<MyListFollowState>();

  final ListFiltering list;

  /// Goes up when a title takes another place by itself: the others make room
  /// for it, and the list stays where it is.
  final int moves;

  /// The titles as they are now, by their ids. It tells which one moved.
  final List<int> order;
  final Widget child;

  /// A title of the list, known by its [key] wherever it goes.
  /// Or by [id], when its key is only for where it is.
  static Widget row({required Key key, Key? id, required Widget child}) => _Row(
    key: key,
    id: id ?? key,
    child: RepaintBoundary(child: child),
  );

  /// The cover of a title in a [row]: what is seen going to its new place.
  static Widget cover({required Widget child}) => _Cover(child: child);

  @override
  State<MyListFollow> createState() => MyListFollowState();
}

class MyListFollowState extends State<MyListFollow>
    with TickerProviderStateMixin {
  static const _slide = Duration(milliseconds: 360);

  static const _toTitle = Duration(milliseconds: 380);

  late final AnimationController _motion;
  late final AnimationController _hop;
  Key? _hopping;
  final _rows = <_RenderRow>{};

  /// The titles on their way over the list, by their ids.
  final _travels = MyListTravels();

  /// Whether a title is on its way: what changes size with it does it at once.
  bool get isTraveling => _travels.isNotEmpty;

  /// More than these at once would only be noise: they slide.
  static const _mostTravels = 3;

  /// Until the list is built with what [_travel] starts.
  var _hasJustMoved = false;

  /// Where each title was before the last change.
  var _from = <Key, Offset>{};
  var _change = 0;
  late Object _arrangement;
  late ListViewMode _layout;

  /// What the titles on screen depend on, besides the list itself.
  Object _read() {
    final list = widget.list;
    return (list.viewMode, list.sortOption, list.sortAscending, list.filterKey);
  }

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this, value: 1)
      ..addStatusListener((status) {
        if (status.isCompleted) _travels.clear();
      });
    _hop = AnimationController(
      vsync: this,
      value: 1,
      duration: const Duration(milliseconds: 520),
    );
    _arrangement = _read();
    _layout = widget.list.viewMode;
    widget.list.addListener(_onList);
  }

  @override
  void didUpdateWidget(MyListFollow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.moves != widget.moves) _travel(oldWidget.order);
    if (oldWidget.list == widget.list) return;
    oldWidget.list.removeListener(_onList);
    widget.list.addListener(_onList);
    _arrangement = _read();
  }

  @override
  void dispose() {
    widget.list.removeListener(_onList);
    _travels.clear();
    _motion.dispose();
    _hop.dispose();
    super.dispose();
  }

  /// Takes the list to the title known by [id], which hops to be seen. Of a
  /// title far away only its place in the list ([part], from 0 to 1) is known.
  Future<void> reveal(Key id, double part) async {
    final duration = AppMotion.of(context, _toTitle);
    for (var tries = 0; tries < 6 && mounted; tries++) {
      final row = _rows.where((row) => row.id == id).firstOrNull;
      final position = row?.position ?? _rows.firstOrNull?.position;
      if (position == null) return;
      final isLast = row != null;
      final to = isLast
          ? RenderAbstractViewport.of(row).getOffsetToReveal(row, 0.35).offset
          : position.maxScrollExtent * part;
      final offset = to.clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if (duration == Duration.zero) {
        position.jumpTo(offset);
        await WidgetsBinding.instance.endOfFrame;
      } else if ((offset - position.pixels).abs() > 1) {
        await position.animateTo(
          offset,
          duration: duration,
          curve: Curves.easeInOutCubic,
        );
      }
      if (!isLast) continue;
      if (!mounted || duration == Duration.zero) return;
      _hopping = id;
      await _hop.forward(from: 0).orCancel.catchError((_) {});
      return;
    }
  }

  /// Heard before the list is built again: the titles are still where they
  /// were.
  void _onList() {
    final arrangement = _read();
    if (arrangement == _arrangement) return;
    _arrangement = arrangement;
    final position = _rows.firstOrNull?.position;
    slide();
    // Rows and covers are not where the others were: they only come up.
    final layout = widget.list.viewMode;
    if (layout != _layout && (!layout.hasCards || !_layout.hasCards)) {
      _from = {};
    }
    _layout = layout;
    if (position != null && position.pixels > 0) position.jumpTo(0);
  }

  /// The titles slide from where they are to where they will be.
  void slide() {
    if (_hasJustMoved) return;
    _travels.clear();
    _start(_slide);
  }

  void _start(Duration time) {
    _from = {for (final row in _rows) row.id: row.place};
    _change++;
    _motion
      ..duration = AppMotion.of(context, time)
      ..forward(from: 0);
  }

  /// The covers of the titles that moved go to their places over the others,
  /// which make room for them.
  void _travel(List<int> before) {
    final now = widget.order;
    final moved = movedItems(before, now);
    final rows = {for (final row in _rows) row.id: row};
    final seen = moved.where((id) => rows[ValueKey(id)]?.isInSight ?? false);
    if (isTraveling ||
        seen.isEmpty ||
        seen.length > _mostTravels ||
        MediaQuery.disableAnimationsOf(context)) {
      return slide();
    }
    _travels.clear();
    // The first title is larger: the one that was and the one that is.
    for (final id in {before.first, now.first, ...seen}) {
      final key = ValueKey(id);
      final travel = rows[key]?.picture(
        MediaQuery.devicePixelRatioOf(context),
        goesUp: now.indexOf(id) < before.indexOf(id),
        isMoving: moved.contains(id),
      );
      if (travel != null) _travels[key] = travel;
    }
    _start(MyListPace.time);
    _hasJustMoved = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _hasJustMoved = false);
  }

  @override
  Widget build(BuildContext context) =>
      _Stage(follow: this, child: widget.child);
}

/// The list, and the titles on their way over it.
class _Stage extends SingleChildRenderObjectWidget {
  const _Stage({required this.follow, required super.child});

  final MyListFollowState follow;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderStage(follow);
}

class _RenderStage extends RenderProxyBox {
  _RenderStage(this._follow);

  final MyListFollowState _follow;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _follow._motion.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _follow._motion.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // The rows find out first where they are now.
    super.paint(context, offset);
    if (!_follow.isTraveling) return;
    final stage = localToGlobal(Offset.zero) & size;
    final rows = {for (final row in _follow._rows) row.id: row};
    context.canvas
      ..save()
      ..clipRect(offset & size)
      ..translate(offset.dx - stage.left, offset.dy - stage.top);
    _follow._travels.paint(context.canvas, stage, _follow._motion.value, {
      for (final MapEntry(:key, value: row) in rows.entries)
        key: (travels: row.isTraveling, cover: row.coverPlace),
    });
    context.canvas.restore();
  }
}

class _Cover extends SingleChildRenderObjectWidget {
  const _Cover({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCover();
}

/// Not there while it is still on its way over the list.
class _RenderCover extends RenderProxyBox {
  _RenderRow? _row;
  var _isAway = false;

  void _onMotion() {
    final row = _row!;
    if (row._t == 0 || row.isCoverAway != _isAway) markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _isAway = _row?.isCoverAway ?? false;
    if (!_isAway) super.paint(context, offset);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var above = parent;
    while (above != null && above is! _RenderRow) {
      above = above.parent;
    }
    _row = above as _RenderRow?;
    _row?._cover = this;
    _row?._follow._motion.addListener(_onMotion);
  }

  @override
  void detach() {
    if (_row?._cover == this) _row?._cover = null;
    _row?._follow._motion.removeListener(_onMotion);
    _row = null;
    super.detach();
  }
}

class _Row extends SingleChildRenderObjectWidget {
  const _Row({required super.key, required this.id, required super.child});

  final Key id;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRow(
    id,
    context.findAncestorStateOfType<MyListFollowState>()!,
    Scrollable.of(context).position,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderRow renderObject) =>
      renderObject.position = Scrollable.of(context).position;
}

/// Finds out where it is only when painted, once the list has its new shape,
/// so that no frame shows a title already in its place. For as long as it
/// slides a finger counts where it is going.
class _RenderRow extends RenderProxyBox {
  _RenderRow(this.id, this._follow, this.position);

  final Key id;
  final MyListFollowState _follow;
  ScrollPosition position;

  /// The part of the slide in which a new title comes up.
  static const _fade = Interval(0, 260 / 360, curve: Curves.easeOut);

  /// About two titles. From farther, the list would be empty until they came.
  static const double _near = 240;

  int? _seen;
  var _isNew = false;
  var _distance = Offset.zero;

  _RenderCover? _cover;

  double get _t => _follow._motion.value;

  Offset get _way =>
      _distance *
      (1 -
          (_follow.isTraveling ? MyListPace.way : Curves.easeOutCubic)
              .transform(_t));

  MyListTravel? get _travel => _follow._travels[id];

  /// Its cover is over the list: it moved, or it is not as large as it was.
  bool get isTraveling {
    final travel = _travel;
    return travel != null &&
        (travel.isMoving ||
            _seen == _follow._change && travel.row.height != size.height);
  }

  bool get isCoverAway => isTraveling && MyListPace.lands.transform(_t) == 0;

  bool get isInSight {
    final Object? viewport = RenderAbstractViewport.maybeOf(this);
    return hasSize &&
        viewport is RenderBox &&
        (viewport.localToGlobal(Offset.zero) & viewport.size).overlaps(
          place & size,
        );
  }

  Rect? get _coverInRow {
    final cover = _cover;
    return cover == null || !cover.hasSize
        ? null
        : MatrixUtils.transformRect(
            cover.getTransformTo(child),
            Offset.zero & cover.size,
          );
  }

  /// Where its cover is on the screen, once it is still.
  Rect? get coverPlace => _coverInRow?.shift(localToGlobal(Offset.zero));

  /// It as it was last painted, fine enough for its cover to grow.
  MyListTravel? picture(
    double pixelRatio, {
    required bool goesUp,
    required bool isMoving,
  }) {
    final boundary = child;
    final cover = _coverInRow;
    if (!isInSight || cover == null || boundary is! RenderRepaintBoundary) {
      return null;
    }
    var isPainted = true;
    assert(() {
      isPainted = !boundary.debugNeedsPaint;
      return true;
    }());
    if (!isPainted) return null;
    return MyListTravel(
      image: boundary.toImageSync(
        pixelRatio:
            pixelRatio * MyListRow.largeCover.width / MyListRow.cover.width,
      ),
      row: place & size,
      cover: cover.shift(place),
      goesUp: goesUp,
      isMoving: isMoving,
    );
  }

  Offset get _shift => _way.translate(0, -_lift);

  double get _lift => _follow._hopping == id
      ? 7 * math.sin(math.pi * Curves.easeOut.transform(_follow._hop.value))
      : 0;

  void _onHop() {
    if (_follow._hopping == id) markNeedsPaint();
  }

  /// Its place on the screen, as it is seen.
  Offset get place => localToGlobal(Offset.zero) + _way;

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _follow._rows.add(this);
    _follow._motion.addListener(markNeedsPaint);
    _follow._hop.addListener(_onHop);
  }

  @override
  void detach() {
    _follow._motion.removeListener(markNeedsPaint);
    _follow._hop.removeListener(_onHop);
    _follow._rows.remove(this);
    super.detach();
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    transform.translateByDouble(_shift.dx, _shift.dy, 0, 1);
  }

  void _settle() {
    if (_seen == _follow._change) return;
    _seen = _follow._change;
    final from = _follow._from[id];
    final distance = from == null
        ? Offset.infinite
        : from - localToGlobal(Offset.zero);
    _isNew = distance.distance > _near || (_travel?.isMoving ?? false);
    _distance = _isNew ? Offset.zero : distance;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_t == 1) {
      layer = null;
      _seen = _follow._change;
      _distance = Offset.zero;
      return super.paint(context, offset.translate(0, -_lift));
    }
    _settle();
    final place = offset + _shift;
    final comesUp = !isTraveling
        ? (!_isNew
              ? null
              : _follow.isTraveling
              ? MyListPace.settles
              : _fade)
        : _travel!.isMoving
        ? MyListPace.arrives
        : MyListPace.settles;
    if (comesUp == null) {
      layer = null;
      return super.paint(context, place);
    }
    layer = context.pushOpacity(
      place,
      (comesUp.transform(_t) * 255).round(),
      super.paint,
      oldLayer: layer as OpacityLayer?,
    );
  }
}
