import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A page that keeps its state, its place and what it last drew while
/// [isHidden]. Unlike `Visibility`, showing it only paints: it builds nothing,
/// lays nothing out and leaves its semantics to whoever hides it.
class HiddenPage extends SingleChildRenderObjectWidget {
  const HiddenPage({super.key, required this.isHidden, super.child});

  final bool isHidden;

  @override
  SingleChildRenderObjectElement createElement() => _HiddenPageElement(this);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHiddenPage(isHidden);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderHiddenPage).isHidden = isHidden;
}

class _HiddenPageElement extends SingleChildRenderObjectElement {
  _HiddenPageElement(HiddenPage super.widget);

  // What tests find on the screen.
  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {
    if (!(widget as HiddenPage).isHidden) {
      super.debugVisitOnstageChildren(visitor);
    }
  }
}

class _RenderHiddenPage extends RenderProxyBox {
  _RenderHiddenPage(this._isHidden);

  bool _isHidden;
  set isHidden(bool value) {
    if (value == _isHidden) return;
    _isHidden = value;
    markNeedsPaint();
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !_isHidden && super.hitTest(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_isHidden) super.paint(context, offset);
  }
}
