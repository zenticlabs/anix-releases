import 'dart:math' as math;

import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

typedef _Landing = ({Rect place, MediaCover cover});

/// The first time a list is seen: its covers come up from under the screen
/// into their places, one after the other, then the rest of the page shows
/// around them. Whatever the layout, as it looks for the covers itself.
class MyListArrival extends StatefulWidget {
  const MyListArrival({super.key, required this.child});

  final Widget child;

  @override
  State<MyListArrival> createState() => _MyListArrivalState();
}

class _MyListArrivalState extends State<MyListArrival>
    with SingleTickerProviderStateMixin {
  static const _flight = 500;
  static const _step = 55;
  static const _lastStep = 5;
  static const _whole = _flight + _step * _lastStep + 75;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _whole),
  );
  List<_Landing> _landings = const [];
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status.isCompleted) setState(() => _landings = const []);
    });
    // Once the page, still out of sight, has its covers in their places.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final landings = MediaQuery.disableAnimationsOf(context)
          ? const <_Landing>[]
          : _find();
      if (landings.isEmpty) {
        _controller.value = 1;
        return;
      }
      setState(() => _landings = landings);
      _controller.forward();
    });
  }

  List<_Landing> _find() {
    final page = context.findRenderObject();
    if (page is! RenderBox || !page.hasSize) return const [];
    _size = page.size;
    final found = <_Landing>[];
    void visit(Element element) {
      final widget = element.widget;
      if (widget is! MediaCover) return element.visitChildElements(visit);
      final box = element.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      final place = box.localToGlobal(Offset.zero, ancestor: page) & box.size;
      if (place.overlaps(Offset.zero & page.size)) {
        found.add((place: place, cover: widget));
      }
    }

    context.visitChildElements(visit);
    return found..sort(
      (a, b) => a.place.top != b.place.top
          ? a.place.top.compareTo(b.place.top)
          : a.place.left.compareTo(b.place.left),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _between(int start, int length) =>
      ((_controller.value * _whole - start) / length).clamp(0, 1);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) => Stack(
      fit: StackFit.expand,
      children: [
        Opacity(opacity: _between(_flight, _whole - _flight), child: child),
        for (final (i, landing) in _landings.indexed) _cover(i, landing),
      ],
    ),
  );

  Widget _cover(int i, _Landing landing) {
    final t = const Cubic(
      0.2,
      0.85,
      0.25,
      1,
    ).transform(_between(_step * math.min(i, _lastStep), _flight));
    final cover = landing.cover;
    return Positioned.fromRect(
      rect: landing.place,
      child: IgnorePointer(
        child: Transform.translate(
          offset: Offset(0, _size.height * (1 - t)),
          child: MediaCover(
            imageUrl: cover.imageUrl,
            coverColorHex: cover.coverColorHex,
            borderRadius: cover.borderRadius,
            decodeWidth: cover.decodeWidth,
            hero: false,
          ),
        ),
      ),
    );
  }
}
