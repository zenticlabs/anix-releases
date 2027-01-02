import 'package:flutter/material.dart';

/// Brings its child in once, [delay] after it is first shown; [builder] draws
/// it from 0 to 1, a little over it with some curves. At its place from the
/// start with reduced motion.
class DelayedEntrance extends StatefulWidget {
  const DelayedEntrance({
    super.key,
    this.delay = Duration.zero,
    required this.duration,
    this.curve = bounce,
    required this.builder,
    required this.child,
  });

  final Duration delay;
  final Duration duration;
  final Curve curve;
  final Widget Function(BuildContext context, double t, Widget child) builder;
  final Widget child;

  /// A hair past its place and back.
  static const Curve bounce = Cubic(0.2, 1.1, 0.35, 1);

  @override
  State<DelayedEntrance> createState() => _DelayedEntranceState();
}

class _DelayedEntranceState extends State<DelayedEntrance>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.delay + widget.duration,
  );
  late final _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMicroseconds / _controller.duration!.inMicroseconds,
      1,
      curve: widget.curve,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.value > 0 || _controller.isAnimating) return;
    MediaQuery.disableAnimationsOf(context)
        ? _controller.value = 1
        : _controller.forward();
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _progress,
    child: widget.child,
    builder: (context, child) =>
        widget.builder(context, _progress.value, child!),
  );
}
