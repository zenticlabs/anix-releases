import 'dart:math' as math;

import 'package:flutter/animation.dart';

/// How a series' page opens out of its card: what moves when, as shares of the
/// whole. [full] and [brief] also run backwards when left halfway.
enum SeriesPace {
  /// The first time a series is opened: its covers are dealt one by one, and
  /// each one's title appears as it lands.
  full(
    opening: Duration(milliseconds: 720),
    closing: Duration(milliseconds: 460),
    first: 0.03,
    step: 0.066,
    flightLength: 0.5,
    flightCurve: Cubic(0.45, 0, 0.12, 1),
    grow: Interval(0, 0.6, curve: Cubic(0.3, 0, 0.1, 1)),
    picture: Interval(0.06, 0.5, curve: Curves.easeOut),
    page: Interval(0, 0.4),
  ),

  /// Every other time: almost together, straight
  /// to their places, with the text there from early on. Nothing to wait for.
  brief(
    opening: Duration(milliseconds: 340),
    closing: Duration(milliseconds: 280),
    first: 0,
    step: 0.025,
    flightLength: 0.78,
    flightCurve: Cubic(0.3, 0, 0.1, 1),
    grow: Interval(0, 0.85, curve: Cubic(0.3, 0, 0.1, 1)),
    picture: Interval(0, 0.5, curve: Curves.easeOut),
    page: Interval(0, 0.6),
  ),

  /// The way back. It isn't an opening run backwards, which would creep first
  /// and crash into the card last: everything leaves at once, on the first
  /// frame, and slows down into its place.
  leaving(
    opening: Duration(milliseconds: 300),
    closing: Duration(milliseconds: 300),
    first: 0,
    step: 0,
    flightLength: 1,
    flightCurve: FlippedCurve(_settle),
    grow: FlippedCurve(_settle),
    picture: Interval(0.55, 1),
    page: Interval(0.15, 0.72),
  );

  static const _settle = Cubic(0.25, 0.35, 0.1, 1);

  const SeriesPace({
    required this.opening,
    required this.closing,
    required this._first,
    required this._step,
    required this._flightLength,
    required this._flightCurve,
    required this.grow,
    required this.picture,
    required this.page,
  });

  final Duration opening;
  final Duration closing;
  final double _first;
  final double _step;
  final double _flightLength;
  final Curve _flightCurve;

  /// The card growing into the page.
  final Curve grow;

  /// The picture behind the page, there almost as soon as the card opens.
  final Curve picture;

  /// The page's black over the list: how soon the card under it is gone, or
  /// seen again. Slow enough that the page's text is there before it is black.
  final Curve page;

  /// Later covers leave together with this one.
  static const int lastOrder = 6;

  /// Whether the covers swing, lean and tick as they land.
  bool get isPlayful => this == full;

  double _start(int order) => _first + _step * math.min(order, lastOrder);

  /// When the cover at [order] is in its place.
  double landing(int order) => _start(order) + _flightLength;

  Curve flight(int order) =>
      Interval(_start(order), landing(order), curve: _flightCurve);

  /// What is written beside that cover.
  Curve reveal(int order) => switch (this) {
    full => Interval(
      landing(order) - 0.12,
      math.min(landing(order) + 0.1, 1),
      curve: Curves.easeOutCubic,
    ),
    brief => const Interval(0.1, 0.55, curve: Curves.easeOut),
    leaving => const Interval(0.6, 1),
  };
}
