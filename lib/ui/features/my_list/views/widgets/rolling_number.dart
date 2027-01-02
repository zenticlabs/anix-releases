import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:flutter/material.dart';

/// A number that rolls to its next value: up when it grows, down when it is
/// undone.
class RollingNumber extends StatefulWidget {
  const RollingNumber(this.value, {super.key, this.style});

  final int value;
  final TextStyle? style;

  @override
  State<RollingNumber> createState() => _RollingNumberState();
}

class _RollingNumberState extends State<RollingNumber>
    with SingleTickerProviderStateMixin {
  static const _time = Duration(milliseconds: 240);
  static const _curve = Cubic(0.23, 1, 0.32, 1);

  late final _roll = AnimationController(vsync: this, value: 1);
  late final _moved = CurvedAnimation(parent: _roll, curve: _curve);
  int? _old;

  @override
  void didUpdateWidget(RollingNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) return;
    _old = oldWidget.value;
    _roll
      ..duration = AppMotion.of(context, _time)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _moved.dispose();
    _roll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedBuilder(
      animation: _moved,
      builder: (context, _) {
        final t = _moved.value;
        final old = _old;
        final now = Text('${widget.value}', maxLines: 1, style: widget.style);
        if (old == null || _roll.isCompleted) return now;
        final way = widget.value > old ? 1.0 : -1.0;
        return Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              child: ExcludeSemantics(
                child: _at(
                  -way * 0.9 * t,
                  1 - t,
                  Text('$old', maxLines: 1, style: widget.style),
                ),
              ),
            ),
            _at(way * 0.9 * (1 - t), t, now),
          ],
        );
      },
    ),
  );

  Widget _at(double offset, double opacity, Widget child) =>
      FractionalTranslation(
        translation: Offset(0, offset),
        child: Opacity(opacity: opacity.clamp(0, 1), child: child),
      );
}
