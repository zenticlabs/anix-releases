import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Draws a cover on its way out of its [slice] of a series' cover: cut to it
/// at 0, whole and in its own place at 1. Only painting moves.
class SliceFlight extends SingleChildRenderObjectWidget {
  const SliceFlight({
    super.key,
    required this.slice,
    required this.progress,
    required Widget super.child,
  });

  final GlobalKey slice;
  final double progress;

  @override
  RenderSliceFlight createRenderObject(BuildContext context) =>
      RenderSliceFlight(slice, progress);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSliceFlight renderObject,
  ) => renderObject
    ..slice = slice
    ..progress = progress;
}

class RenderSliceFlight extends RenderProxyBox {
  RenderSliceFlight(this._slice, this._progress);

  GlobalKey _slice;
  set slice(GlobalKey value) {
    if (value == _slice) return;
    _slice = value;
    markNeedsPaint();
  }

  double _progress;
  set progress(double value) {
    if (value == _progress) return;
    _progress = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final from = _slice.currentContext?.findRenderObject();
    if (_progress >= 1 || from is! RenderBox || !from.hasSize) {
      return super.paint(context, offset);
    }
    final center = size.center(Offset.zero);
    final start = from.size.height / size.height;
    final left = 1 - _progress;
    // Both boxes have their places by the time anything is painted.
    final away =
        (from.localToGlobal(from.size.center(Offset.zero)) -
            localToGlobal(center)) *
        left;
    final scale = start + (1 - start) * _progress;
    final cut = (size.width - from.size.width / start) / 2 * left;
    context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.translationValues(center.dx + away.dx, center.dy + away.dy, 0)
        ..scaleByDouble(scale, scale, 1, 1)
        ..translateByDouble(-center.dx, -center.dy, 0, 1),
      (context, offset) => context.pushClipRect(
        needsCompositing,
        offset,
        Rect.fromLTRB(cut, 0, size.width - cut, size.height),
        super.paint,
      ),
    );
  }
}
