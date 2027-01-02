import 'package:flutter/material.dart';

/// Fades the left edge of a scrollable with a gradient painted over it, which
/// costs no layer as a [ShaderMask] does.
class EdgeFadeOverlay extends StatelessWidget {
  const EdgeFadeOverlay({
    super.key,
    required this.fadeColor,
    required this.child,
  });

  final Color fadeColor;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      Positioned(
        top: 0,
        bottom: 0,
        left: 0,
        width: 16,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [fadeColor, fadeColor.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
