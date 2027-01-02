import 'package:anix/core/theme/app_nav_style.dart';
import 'package:flutter/material.dart';

/// Brings the bottom bar up from the foot of the screen when its [style]
/// changes, to show where the change is.
class NavBarRise extends StatefulWidget {
  const NavBarRise({super.key, required this.style, required this.child});

  final AppNavStyle style;
  final Widget child;

  @override
  State<NavBarRise> createState() => _NavBarRiseState();
}

class _NavBarRiseState extends State<NavBarRise>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  late final _place = _controller.drive(
    Tween(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).chain(CurveTween(curve: const Cubic(0.2, 1.1, 0.35, 1))),
  );

  @override
  void didUpdateWidget(NavBarRise oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.style == widget.style) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SlideTransition(position: _place, child: widget.child);
}
