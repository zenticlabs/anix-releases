import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_pace.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shows a series' page ([child]) through a window that grows from the card
/// [from], with the covers in flight over it.
class SeriesFlightLayer extends StatefulWidget {
  const SeriesFlightLayer({
    super.key,
    required this.animation,
    required this.pace,
    required this.flying,
    required this.group,
    required this.from,
    required this.to,
    required this.child,
  });

  final Animation<double> animation;
  final ValueNotifier<SeriesPace> pace;

  /// Told which covers of the page are in the air.
  final ValueNotifier<Set<Object>> flying;
  final SeriesGroup group;
  final SeriesSpotsState? from;
  final GlobalKey<SeriesSpotsState> to;
  final Widget child;

  @override
  State<SeriesFlightLayer> createState() => _SeriesFlightLayerState();
}

class _SeriesFlightLayerState extends State<SeriesFlightLayer> {
  static const _cardRadius = 20.0;

  final _childKey = GlobalKey();
  List<_Flight> _flights = const [];

  /// The card, and what its list shows of it.
  Rect? _card;
  Rect? _viewport;
  double _last = 0;

  @override
  void initState() {
    super.initState();
    _card = widget.from?.bounds;
    _viewport = widget.from?.viewport;
    widget.animation
      ..addStatusListener(_onStatus)
      ..addListener(_tick);
    _measureAfterLayout();
  }

  @override
  void dispose() {
    widget.animation
      ..removeStatusListener(_onStatus)
      ..removeListener(_tick);
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    // On the way back the page may be scrolled, and the card may have moved.
    if (status == AnimationStatus.reverse) _measureAfterLayout();
  }

  void _measureAfterLayout() =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _measure();
      });

  void _measure() {
    final page = widget.to.currentState;
    final card = widget.from;
    if (page == null || !widget.animation.isAnimating) return;
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    final bounds = card?.bounds;
    final fallback = card?.ids.map(card.rectOf).nonNulls.lastOrNull;
    final first = widget.group.completed.first.media;
    final completed = {
      for (final part in widget.group.completed) part.media.id,
    };
    final isLeaving = widget.pace.value == SeriesPace.leaving;
    final flights = <_Flight>[];
    void add(Object id, int order, Media media) {
      final to = page.rectOf(id);
      final own = card?.rectOf(media.id);
      final start = own ?? fallback;
      if (to == null || start == null || bounds == null) return;
      if (!to.overlaps(screen)) return;
      // Nowhere on the card to land: it leaves with the page.
      if (own == null && isLeaving) return;
      flights.add(
        _Flight(
          id: id,
          order: order,
          media: media,
          from: start,
          to: to,
          fromRadius: (start.left - bounds.left).abs() < 2
              ? const BorderRadius.horizontal(
                  left: Radius.circular(_cardRadius),
                )
              : BorderRadius.zero,
          toRadius: BorderRadius.circular(page.radiusOf(id)),
          onCard: own != null,
        ),
      );
    }

    for (final (i, part) in widget.group.parts.indexed) {
      if (completed.contains(part.media.id)) {
        add(part.media.id, i + 1, part.media);
      }
    }
    add(SeriesSpots.lead, 0, first);
    // The covers the card shows go over the ones hidden behind them, and the
    // first to leave over the next.
    flights.sort(
      (a, b) => a.onCard == b.onCard
          ? b.order.compareTo(a.order)
          : (a.onCard ? 1 : -1),
    );
    setState(() {
      _card = bounds;
      _viewport = card?.viewport;
      _flights = flights;
    });
    widget.flying.value = {for (final flight in flights) flight.id};
  }

  /// A tick under the finger for each cover that lands.
  void _tick() {
    final t = widget.animation.value;
    final pace = widget.pace.value;
    if (pace.isPlayful &&
        widget.animation.status == AnimationStatus.forward &&
        _flights.any((flight) {
          final landing = pace.landing(flight.order);
          return _last < landing && t >= landing;
        })) {
      unawaited(HapticFeedback.selectionClick());
    }
    _last = t;
  }

  @override
  Widget build(BuildContext context) {
    final page = KeyedSubtree(key: _childKey, child: widget.child);
    return AnimatedBuilder(
      animation: widget.animation,
      child: page,
      builder: (context, page) {
        final t = widget.animation.value;
        final pace = widget.pace.value;
        final done = t >= 1;
        final grown = done ? 1.0 : pace.grow.transform(t);
        final screen = Offset.zero & MediaQuery.sizeOf(context);
        final card = _card;
        final window = card == null ? screen : Rect.lerp(card, screen, grown)!;
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              clipBehavior: done ? Clip.none : Clip.antiAlias,
              clipper: _Window(
                RRect.fromRectAndRadius(
                  window.intersect(_shown(screen, grown)),
                  Radius.circular(_cardRadius * (1 - grown)),
                ),
              ),
              child: ColoredBox(
                color: AppTheme.amoledBlack.withValues(
                  alpha: pace.page.transform(t),
                ),
                child: page,
              ),
            ),
            if (!done && t > 0)
              IgnorePointer(
                child: ClipRect(
                  clipper: _Shown(_shown(screen, grown)),
                  child: Stack(
                    children: [
                      for (final flight in _flights)
                        if (t < pace.landing(flight.order))
                          flight.build(t, pace),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// A card half under the header opens from the half that shows.
  Rect _shown(Rect screen, double grown) {
    final viewport = _viewport;
    return viewport == null
        ? screen
        : Rect.lerp(viewport, screen, math.min(grown * 4, 1))!;
  }
}

/// One cover on its way from the card to the page.
class _Flight {
  _Flight({
    required this.id,
    required this.order,
    required this.media,
    required this.from,
    required this.to,
    required this.fromRadius,
    required this.toRadius,
    required this.onCard,
  }) : _path = MaterialRectArcTween(begin: from, end: to),
       _straight = RectTween(begin: from, end: to);

  final Object id;
  final int order;
  final Media media;
  final Rect from;
  final Rect to;
  final BorderRadius fromRadius;
  final BorderRadius toRadius;

  /// Whether the card shows this cover, and not only stands for it.
  final bool onCard;
  final RectTween _path;
  final RectTween _straight;

  Widget build(double t, SeriesPace pace) {
    final progress = pace.flight(order).transform(t);
    // Swings out like a card dealt from a fan, closer and leaning into the
    // turn, most of all halfway; the later ones wider.
    final air = pace.isPlayful ? math.sin(progress * math.pi) : 0.0;
    final isLead = order == 0;
    final swing = isLead
        ? 0.0
        : 34.0 + 13 * math.min(order, SeriesPace.lastOrder);
    return Positioned.fromRect(
      key: ValueKey(id),
      rect: (pace.isPlayful ? _path : _straight)
          .transform(progress)!
          .translate(air * swing, 0),
      child: Transform.rotate(
        angle: air * (isLead ? -0.08 : 0.2),
        child: Transform.scale(
          scale: 1 + air * (isLead ? 0.12 : 0.42),
          child: ClipRRect(
            borderRadius: BorderRadius.lerp(fromRadius, toRadius, progress)!,
            child: MediaCover(
              imageUrl: media.bestCover,
              coverColorHex: media.coverColorHex,
              borderRadius: 0,
              hero: false,
            ),
          ),
        ),
      ),
    );
  }
}

class _Window extends CustomClipper<RRect> {
  const _Window(this.window);

  final RRect window;

  @override
  RRect getClip(Size size) => window;

  @override
  bool shouldReclip(_Window oldClipper) => window != oldClipper.window;
}

class _Shown extends CustomClipper<Rect> {
  const _Shown(this.shown);

  final Rect shown;

  @override
  Rect getClip(Size size) => shown;

  @override
  bool shouldReclip(_Shown oldClipper) => shown != oldClipper.shown;
}
