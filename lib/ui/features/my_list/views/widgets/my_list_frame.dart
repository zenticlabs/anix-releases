import 'dart:math' as math;

import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_arrival.dart';
import 'package:flutter/material.dart';

/// Holds the page of the open list right under its tab. Covers go out of sight
/// [room] before the tabs, and the line over them has that room too for a
/// finger.
class MyListUnderTabs extends StatelessWidget {
  const MyListUnderTabs({super.key, required this.child});

  final Widget child;

  static const double room = 10;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // Cut where the cover below is solid: its own edge, between two pixels,
      // lets a line of the titles through.
      Positioned.fill(
        child: ClipRect(clipper: const _UnderEdge(), child: child),
      ),
      const Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: room,
        child: IgnorePointer(child: ColoredBox(color: HorizonColors.page)),
      ),
    ],
  );
}

class _UnderEdge extends CustomClipper<Rect> {
  const _UnderEdge();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, 1, size.width, size.height);

  @override
  bool shouldReclip(_UnderEdge oldClipper) => false;
}

/// A list that has just been opened comes up whole, or as a [MyListArrival]
/// when it is the first time of all.
class MyListFadeIn extends StatefulWidget {
  const MyListFadeIn({super.key, this.arrives = false, required this.child});

  final bool arrives;
  final Widget child;

  @override
  State<MyListFadeIn> createState() => _MyListFadeInState();
}

class _MyListFadeInState extends State<MyListFadeIn> {
  /// As it opened: later, the list would start over.
  late final _arrives = widget.arrives;

  @override
  Widget build(BuildContext context) => _arrives
      ? MyListArrival(child: widget.child)
      : _fade(context, widget.child);

  Widget _fade(BuildContext context, Widget child) =>
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: AppMotion.of(context, AppMotion.section),
        curve: Curves.easeOut,
        builder: (context, t, child) =>
            Opacity(opacity: math.min(t, 1), child: child),
        child: child,
      );
}
