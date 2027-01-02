import 'package:anix/ui/core/widgets/section_blend.dart';
import 'package:flutter/material.dart';

/// Fades and lifts a list item in, a little after the one before it.
///
/// Only items built within [window] of [startedAt] animate, so cards that
/// scroll into view later (or back into view) just appear. Skipped while a
/// [SectionBlend] brings them and when the system asks for reduced motion.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.startedAt,
    required this.child,
  });

  final int index;
  final DateTime startedAt;
  final Widget child;

  static const window = Duration(milliseconds: 600);
  static const _step = Duration(milliseconds: 45);
  static const _duration = Duration(milliseconds: 320);
  static const _maxStaggered = 8;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _progress;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final fresh =
        DateTime.now().difference(widget.startedAt) < StaggeredEntrance.window;
    if (!fresh ||
        SectionBlend.isBlending(context) ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    final slot = widget.index.clamp(0, StaggeredEntrance._maxStaggered);
    final delay = StaggeredEntrance._step * slot;
    final total = delay + StaggeredEntrance._duration;
    final controller = AnimationController(vsync: this, duration: total);
    _controller = controller;
    _progress = CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: Curves.easeOutCubic,
      ),
    );
    controller.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    if (progress == null) return widget.child;
    return AnimatedBuilder(
      animation: progress,
      child: widget.child,
      builder: (context, child) {
        final t = progress.value;
        // The same tree once it is over: another one would build the item anew.
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }
}
