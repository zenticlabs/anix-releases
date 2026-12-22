import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Lets a media cover fly to the detail screen header from any screen.
///
/// Every instance has its own hero tag, so a title shown twice on one screen
/// (e.g. in two Explore rows) never clashes. When a detail screen opens,
/// [tagFor] picks the visible cover of that title nearest to the last touch
/// (its text or buttons open it too) and the header flies from it. The flight
/// shows the cover being left, already decoded, so nothing flashes.
class CoverHero extends StatefulWidget {
  const CoverHero({
    super.key,
    required this.url,
    this.morphs = false,
    required this.child,
  });

  /// The cover image URL, which identifies the media.
  final String url;

  /// Whether [child] is another picture, which fades into the cover in flight.
  final bool morphs;
  final Widget child;

  static final Map<String, Set<_CoverHeroState>> _mounted = {};
  static Offset? _lastTouch;

  static void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) _lastTouch = event.position;
  }

  /// The hero tag of the on-screen cover for [url] to fly from, if any.
  static Object? tagFor(String? url) {
    if (url == null) return null;
    final onScreen = [
      for (final state in _mounted[url] ?? const <_CoverHeroState>{})
        if (state._visibleRect case final rect?) (state: state, rect: rect),
    ];
    if (onScreen.length < 2) return onScreen.firstOrNull?.state;
    final touch = _lastTouch;
    if (touch == null) return null;
    double distance(Rect rect) =>
        (touch -
                Offset(
                  touch.dx.clamp(rect.left, rect.right),
                  touch.dy.clamp(rect.top, rect.bottom),
                ))
            .distanceSquared;
    return onScreen
        .reduce((a, b) => distance(b.rect) < distance(a.rect) ? b : a)
        .state;
  }

  /// Wraps a destination cover in the hero it flies to, when there is one.
  static Widget destination({required Object? tag, required Widget child}) {
    if (tag == null) return child;
    return Hero(tag: tag, flightShuttleBuilder: _shuttle, child: child);
  }

  static Widget _shuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final from = fromHeroContext.widget;
    final to = toHeroContext.widget;
    if (from is! Hero) return (to as Hero).child;
    final source = from.tag;
    if (to is! Hero || source is! _CoverHeroState || !source.widget.morphs) {
      return from.child;
    }
    final isOpening = direction == HeroFlightDirection.push;
    return Stack(
      fit: StackFit.expand,
      children: [
        isOpening ? from.child : to.child,
        FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0, 0.6),
          ),
          child: isOpening ? to.child : from.child,
        ),
      ],
    );
  }

  @override
  State<CoverHero> createState() => _CoverHeroState();
}

class _CoverHeroState extends State<CoverHero> {
  @override
  void initState() {
    super.initState();
    if (CoverHero._mounted.isEmpty) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(
        CoverHero._onPointer,
      );
    }
    CoverHero._mounted.putIfAbsent(widget.url, () => {}).add(this);
  }

  @override
  void didUpdateWidget(CoverHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      CoverHero._mounted.putIfAbsent(widget.url, () => {}).add(this);
      _forget(oldWidget.url);
    }
  }

  @override
  void dispose() {
    _forget(widget.url);
    if (CoverHero._mounted.isEmpty) {
      CoverHero._lastTouch = null;
      GestureBinding.instance.pointerRouter.removeGlobalRoute(
        CoverHero._onPointer,
      );
    }
    super.dispose();
  }

  /// Where it is on the screen; null when it can't be seen: scrolled away,
  /// under another screen or in a tab that isn't shown.
  Rect? get _visibleRect {
    if (!mounted ||
        !(ModalRoute.of(context)?.isCurrent ?? true) ||
        !Visibility.of(context)) {
      return null;
    }
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    return rect.overlaps(Offset.zero & MediaQuery.sizeOf(context))
        ? rect
        : null;
  }

  void _forget(String url) {
    final set = CoverHero._mounted[url];
    set?.remove(this);
    if (set != null && set.isEmpty) CoverHero._mounted.remove(url);
  }

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: this,
      flightShuttleBuilder: CoverHero._shuttle,
      child: widget.child,
    );
  }
}
