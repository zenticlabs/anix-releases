import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:flutter/material.dart';

/// Fades its content in each time [value] changes, e.g. when another tab is
/// chosen; a change halfway starts over with the newest content. The first
/// content just appears, as it does with reduced motion. [builder] gets the
/// opacity, for a `FadeTransition` or a `SliverFadeTransition`.
class SwitchFade extends StatefulWidget {
  const SwitchFade({super.key, required this.value, required this.builder});

  /// Half visible from the first frame: from nothing, it looks like a blink.
  static const double startOpacity = 0.5;

  final Object? value;
  final Widget Function(BuildContext context, Animation<double> opacity)
  builder;

  @override
  State<SwitchFade> createState() => _SwitchFadeState();
}

class _SwitchFadeState extends State<SwitchFade>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, value: 1);
  late final _opacity = _controller.drive(
    Tween<double>(
      begin: SwitchFade.startOpacity,
      end: 1,
    ).chain(CurveTween(curve: Curves.easeOut)),
  );

  @override
  void didUpdateWidget(SwitchFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) return;
    final duration = AppMotion.of(context, AppMotion.content);
    if (duration == Duration.zero) {
      _controller.value = 1;
      return;
    }
    _controller
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _opacity);
}
