import 'package:flutter/material.dart';

/// Paints a lightweight gradient fade over the leading or trailing edge of a
/// scrollable without invoking an offscreen [ShaderMask] `saveLayer` pass.
class EdgeFadeOverlay extends StatelessWidget {
  const EdgeFadeOverlay({
    super.key,
    required this.fadeColor,
    required this.child,
    this.fadeLeft = false,
    this.fadeRight = true,
    this.fadeWidth = 22,
  });

  final Color fadeColor;
  final Widget child;
  final bool fadeLeft;
  final bool fadeRight;
  final double fadeWidth;

  @override
  Widget build(BuildContext context) {
    final transparent = fadeColor.withValues(alpha: 0);
    return Stack(
      children: [
        child,
        if (fadeLeft)
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: fadeWidth,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [fadeColor, transparent]),
                ),
              ),
            ),
          ),
        if (fadeRight)
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            width: fadeWidth,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [transparent, fadeColor]),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
