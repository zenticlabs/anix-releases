import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The look of the cards of the Feed and the Forum: a flat fill close to the
/// page's, without an outline.
abstract final class TabCard {
  static const double radius = 18;

  static final Color fill = Color.lerp(
    AppTheme.surfaceBase,
    AppTheme.surfaceElevated,
    0.25,
  )!;

  static final BoxDecoration decoration = BoxDecoration(
    color: fill,
    borderRadius: BorderRadius.circular(radius),
  );
}

/// The picture at the left of a [TabCard]: whole, rounded and in a margin.
class TabCardCover extends StatelessWidget {
  const TabCardCover({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 8, 0, 8),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(width: 84, child: child),
    ),
  );
}
