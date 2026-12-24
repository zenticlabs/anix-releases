import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A header as tall as its [child] that scrolls away until only its last
/// [footExtent] pixels are left, which stay at the top (a row of tabs under
/// the room a fixed bar takes). The child is laid out and painted once.
class PinnedFootSliver extends SingleChildRenderObjectWidget {
  const PinnedFootSliver({
    super.key,
    required this.footExtent,
    required Widget super.child,
  });

  final double footExtent;

  @override
  RenderPinnedFootSliver createRenderObject(BuildContext context) =>
      RenderPinnedFootSliver(footExtent: footExtent);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPinnedFootSliver renderObject,
  ) => renderObject.footExtent = footExtent;
}

class RenderPinnedFootSliver extends RenderSliverSingleBoxAdapter {
  RenderPinnedFootSliver({required this._footExtent});

  double _footExtent;
  set footExtent(double value) {
    if (value == _footExtent) return;
    _footExtent = value;
    markNeedsLayout();
  }

  /// How much of the child is above the top edge.
  double _scrolled = 0;

  @override
  void performLayout() {
    final box = child!
      ..layout(constraints.asBoxConstraints(), parentUsesSize: true);
    final height = box.size.height;
    final foot = math.min(_footExtent, height);
    _scrolled = constraints.scrollOffset.clamp(0.0, height - foot);
    final paintExtent = math.min(
      height - _scrolled,
      constraints.remainingPaintExtent,
    );
    geometry = SliverGeometry(
      scrollExtent: height,
      paintOrigin: math.min(0, constraints.overlap),
      paintExtent: paintExtent,
      layoutExtent: (height - constraints.scrollOffset).clamp(0.0, paintExtent),
      maxPaintExtent: height,
      maxScrollObstructionExtent: foot,
      cacheExtent: calculateCacheOffset(constraints, from: 0, to: height),
      hasVisualOverflow: true,
    );
    (box.parentData! as SliverPhysicalParentData).paintOffset = Offset(
      0,
      -_scrolled,
    );
  }

  @override
  double childMainAxisPosition(RenderBox child) => -_scrolled;
}
