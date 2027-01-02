import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// The pace of a title going to its new place in the list: its words dissolve
/// where it was, only its cover travels, and the words come back there.
abstract final class MyListPace {
  static const Duration time = Duration(milliseconds: 760);

  static Interval _part(int from, int to, [Curve curve = Curves.linear]) =>
      Interval(
        from / time.inMilliseconds,
        to / time.inMilliseconds,
        curve: curve,
      );

  /// Of the cover, and of the titles that make room for it.
  static final Curve way = _part(0, 640, const Cubic(0.45, 0, 0.1, 1));

  /// Of the words where the title was.
  static final Curve leaves = _part(0, 160);

  /// Of the title where it goes.
  static final Curve arrives = _part(400, 680, Curves.easeOutCubic);

  /// Of a title that stays near and only changes size.
  static final Curve settles = _part(270, 510, Curves.easeOut);

  /// Of the cover that traveled, once the title is whole under it.
  static final Curve lands = _part(680, 760);
}

/// A title as it was before it moved, painted over the list on its way.
class MyListTravel {
  MyListTravel({
    required this.image,
    required this.row,
    required this.cover,
    required this.goesUp,
    required this.isMoving,
  });

  /// The whole row.
  final ui.Image image;

  /// Where the row and its cover were on the screen.
  final Rect row;
  final Rect cover;

  /// Where to, when its new place is too far to be known.
  final bool goesUp;

  /// It changes place. The others only change size where they are.
  final bool isMoving;

  static double _smooth(double t) => t * t * (3 - 2 * t);

  /// [to] is where its cover goes, or null when that is out of the list, which
  /// takes [stage] on the screen.
  void paint(Canvas canvas, Rect stage, Rect? to, double t) {
    final go = MyListPace.way.transform(t);
    final end =
        to ??
        cover.shift(
          Offset(
            0,
            goesUp ? stage.top - cover.bottom : stage.bottom - cover.top,
          ),
        );
    // It grows only near its place, or it would cover the names it passes.
    final size = isMoving ? _smooth(((go - 0.6) / 0.4).clamp(0, 1)) : go;
    final place =
        Offset.lerp(cover.topLeft, end.topLeft, go)! &
        Size.lerp(cover.size, end.size, size)!;

    final words = 1 - MyListPace.leaves.transform(t);
    if (words > 0) {
      final shift = isMoving ? Offset.zero : place.topLeft - cover.topLeft;
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(row.shift(shift))
            ..addRect(cover.shift(shift)),
        );
      _draw(canvas, row, row.shift(shift), words);
      canvas.restore();
    }
    _draw(canvas, cover, place, 1 - MyListPace.lands.transform(t));
  }

  /// The part of the row that was at [from], now at [to].
  void _draw(Canvas canvas, Rect from, Rect to, double opacity) {
    final scale = image.width / row.width;
    final part = from.shift(-row.topLeft);
    canvas.drawImageRect(
      image,
      Rect.fromLTRB(
        part.left * scale,
        part.top * scale,
        part.right * scale,
        part.bottom * scale,
      ),
      to,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Colors.black.withValues(alpha: opacity),
    );
  }

  void dispose() => image.dispose();
}

/// The titles on their way, by the key of each.
class MyListTravels {
  final _all = <Key, MyListTravel>{};

  bool get isNotEmpty => _all.isNotEmpty;

  MyListTravel? operator [](Key id) => _all[id];

  void operator []=(Key id, MyListTravel travel) => _all[id] = travel;

  void clear() {
    for (final travel in _all.values) {
      travel.dispose();
    }
    _all.clear();
  }

  /// The ones that change place over the ones that stay near. [rows] are the
  /// rows there are now: whether each does travel, and where its cover goes.
  void paint(
    Canvas canvas,
    Rect stage,
    double t,
    Map<Key, ({bool travels, Rect? cover})> rows,
  ) {
    for (final isMoving in [false, true]) {
      for (final MapEntry(:key, value: travel) in _all.entries) {
        final row = rows[key];
        if (travel.isMoving != isMoving || row?.travels == false) continue;
        travel.paint(canvas, stage, row?.cover, t);
      }
    }
  }
}
