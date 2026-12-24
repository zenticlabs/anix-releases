import 'dart:math' as math;

import 'package:anix/ui/core/tabs/tab_pose.dart';
import 'package:flutter/widgets.dart';

/// An icon of the bottom bar that hops
/// once when its tab opens, then settles like a spring. It answers right under
/// the finger, from the first frame on.
class NavIconHop extends StatefulWidget {
  const NavIconHop({super.key, required this.isSelected, required this.child});

  final bool isSelected;
  final Widget child;

  /// How far up the icon goes, in logical pixels.
  static const height = 6.0;

  /// How high the icon is at [t]: 1 is the top of the hop, below 0 it dips a
  /// little under its place before it rests.
  static double heightAt(double t) =>
      math.exp(-3.5 * t) * math.sin(2 * math.pi * t) / 0.4826;

  @override
  State<NavIconHop> createState() => _NavIconHopState();
}

class _NavIconHopState extends State<NavIconHop>
    with SingleTickerProviderStateMixin {
  late final _hop = AnimationController(
    vsync: this,
    // It comes to rest together with the page.
    duration: tabMoveDuration,
    value: 1,
  );

  @override
  void didUpdateWidget(NavIconHop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isSelected) {
      _hop.value = 1;
    } else if (!oldWidget.isSelected &&
        !MediaQuery.disableAnimationsOf(context)) {
      _hop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _hop,
    child: widget.child,
    builder: (context, child) {
      final up = _hop.isCompleted ? 0.0 : NavIconHop.heightAt(_hop.value);
      return Transform.translate(
        offset: Offset(0, -NavIconHop.height * up),
        child: Transform.scale(scale: 1 + 0.14 * up, child: child),
      );
    },
  );
}
