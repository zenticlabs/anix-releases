import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The last row of a list with a button floating over its end. When the row
/// would open half under that button ([covered] from the bottom), it starts
/// right below the screen instead, and catches up with the row before it as
/// the list scrolls to its end.
class SliverClearOfPill extends SingleChildRenderObjectWidget {
  const SliverClearOfPill({
    super.key,
    required this.covered,
    required Widget super.child,
  });

  final double covered;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSliverClearOfPill(covered);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderSliverClearOfPill).covered = covered;
}

class _RenderSliverClearOfPill extends RenderSliverSingleBoxAdapter {
  _RenderSliverClearOfPill(this._covered);

  double _covered;
  set covered(double value) {
    if (value == _covered) return;
    _covered = value;
    markNeedsLayout();
  }

  double _gap = 0;

  @override
  void performLayout() {
    final constraints = this.constraints;
    final child = this.child!
      ..layout(constraints.asBoxConstraints(), parentUsesSize: true);
    final height = child.size.height;
    final top = constraints.precedingScrollExtent;
    final screen = constraints.viewportMainAxisExtent;
    _gap = top < screen && top + height > screen - _covered ? screen - top : 0;
    final extent = _gap + height;
    if (_gap > 0) {
      final scrolled = top - screen + constraints.remainingPaintExtent;
      final end = height + _covered;
      _gap *= 1 - (scrolled / end).clamp(0, 1);
    }
    final painted = calculatePaintOffset(constraints, from: 0, to: extent);
    geometry = SliverGeometry(
      scrollExtent: extent,
      paintExtent: painted,
      cacheExtent: calculateCacheOffset(constraints, from: 0, to: extent),
      maxPaintExtent: extent,
      hitTestExtent: painted,
      hasVisualOverflow:
          extent > constraints.remainingPaintExtent ||
          constraints.scrollOffset > 0,
    );
    (child.parentData! as SliverPhysicalParentData).paintOffset = Offset(
      0,
      _gap - constraints.scrollOffset,
    );
  }

  @override
  double childMainAxisPosition(RenderBox child) =>
      _gap - constraints.scrollOffset;
}
