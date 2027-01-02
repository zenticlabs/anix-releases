import 'package:anix/ui/features/my_list/views/widgets/series_pace.dart';
import 'package:flutter/material.dart';

/// Where a series' covers are, on its card and on its page, so the page can
/// open by flying each from one to the other (`SeriesPageRoute`).
class SeriesSpots extends StatefulWidget {
  const SeriesSpots({super.key, this.cardRadius = 20, required this.child});

  /// How round the card is, and the left side of its first cover.
  final double cardRadius;

  /// The spot of the large cover on the page.
  static const Object lead = 'lead';

  static SeriesSpotsState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<SeriesSpotsState>();

  final Widget child;

  @override
  State<SeriesSpots> createState() => SeriesSpotsState();
}

class SeriesSpotsState extends State<SeriesSpots> {
  final Map<Object, _SeriesSpotState> _spots = {};

  /// The spots there are now.
  Iterable<Object> get ids => _spots.keys;

  /// The box of the whole card or page on the screen, null once it is gone.
  Rect? get bounds => mounted ? _rectOf(context) : null;

  /// The part of the screen the list it is in shows.
  Rect? get viewport {
    final list = mounted ? Scrollable.maybeOf(context) : null;
    return list == null ? null : _rectOf(list.context);
  }

  Rect? rectOf(Object id) {
    final spot = _spots[id];
    return spot == null || !spot.mounted ? null : _rectOf(spot.context);
  }

  double get cardRadius => widget.cardRadius;

  double radiusOf(Object id) => _spots[id]?.widget.radius ?? 0;

  static Rect? _rectOf(BuildContext context) {
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize && box.attached
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Marks [child] as the place of the cover [id] in the [SeriesSpots] around
/// it. On the page, it stays empty until its cover lands ([order]).
class SeriesSpot extends StatefulWidget {
  const SeriesSpot({
    super.key,
    required this.id,
    this.radius = 0,
    this.order = 0,
    required this.child,
  });

  final Object id;
  final double radius;
  final int order;
  final Widget child;

  @override
  State<SeriesSpot> createState() => _SeriesSpotState();
}

class _SeriesSpotState extends State<SeriesSpot> {
  SeriesSpotsState? _spots;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _spots = SeriesSpots.maybeOf(context);
    _spots?._spots[widget.id] = this;
  }

  @override
  void didUpdateWidget(SeriesSpot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id == widget.id) return;
    _forget(oldWidget.id);
    _spots?._spots[widget.id] = this;
  }

  @override
  void dispose() {
    _forget(widget.id);
    super.dispose();
  }

  void _forget(Object id) {
    if (_spots?._spots[id] == this) _spots?._spots.remove(id);
  }

  @override
  Widget build(BuildContext context) {
    final opening = SeriesOpening.maybeOf(context);
    if (opening == null) return widget.child;
    return ListenableBuilder(
      listenable: Listenable.merge([opening.animation, opening.flying]),
      child: widget.child,
      builder: (context, child) {
        final t = opening.animation.value;
        if (opening.flying.value.contains(widget.id)) {
          return Visibility.maintain(
            visible: t >= opening.pace.value.landing(widget.order),
            child: child!,
          );
        }
        return Opacity(
          opacity: opening.pace.value.reveal(widget.order).transform(t),
          child: child,
        );
      },
    );
  }
}

/// The opening of a series' page as it goes, for what is on the page.
class SeriesOpening extends InheritedWidget {
  const SeriesOpening({
    super.key,
    required this.animation,
    required this.pace,
    required this.flying,
    required super.child,
  });

  static SeriesOpening? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SeriesOpening>();

  final Animation<double> animation;

  /// Changes only between opening and closing, with the page at rest.
  final ValueNotifier<SeriesPace> pace;

  /// The spots of the page whose covers fly in; the others fade in.
  final ValueNotifier<Set<Object>> flying;

  @override
  bool updateShouldNotify(SeriesOpening oldWidget) =>
      animation != oldWidget.animation ||
      pace != oldWidget.pace ||
      flying != oldWidget.flying;
}

/// Fades and slides [child] in as the cover at [order] lands.
class SeriesReveal extends StatelessWidget {
  const SeriesReveal({
    super.key,
    required this.order,
    this.offset = const Offset(-18, 0),
    required this.child,
  });

  final int order;
  final Offset offset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final opening = SeriesOpening.maybeOf(context);
    if (opening == null) return child;
    return AnimatedBuilder(
      animation: opening.animation,
      child: child,
      builder: (context, child) {
        final t = opening.pace.value
            .reveal(order)
            .transform(opening.animation.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: offset * (1 - t), child: child),
        );
      },
    );
  }
}

/// Brings the page's picture in ([child]), settling from a little closer.
class SeriesPictureReveal extends StatelessWidget {
  const SeriesPictureReveal({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final opening = SeriesOpening.maybeOf(context);
    if (opening == null) return child;
    return AnimatedBuilder(
      animation: opening.animation,
      child: child,
      builder: (context, child) {
        final t = opening.animation.value;
        return Opacity(
          opacity: opening.pace.value.picture.transform(t),
          child: Transform.scale(
            scale: 1.35 - 0.35 * Curves.easeOutCubic.transform(t),
            child: child,
          ),
        );
      },
    );
  }
}
