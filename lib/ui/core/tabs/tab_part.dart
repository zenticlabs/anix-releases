import 'package:anix/ui/core/tabs/tab_pose.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

export 'package:anix/ui/core/tabs/tab_pose.dart' show TabPartKind;

/// What a page of a `TabSlide` is doing.
class TabSlot {
  TabSlot(this.animation);

  /// 0 to 1 over the whole change of tabs.
  final Animation<double> animation;
  TabRole role = TabRole.still;

  /// Whether the old picture stays in sight while the new one uncovers.
  bool hasOldPicture = false;

  /// Where the page comes from: 1 is the right.
  double side = 1;

  /// Pages made of [TabPart]s shown in it.
  int parts = 0;
  bool get hasParts => parts > 0;

  /// Milliseconds into the change.
  double get now => animation.value * tabMoveDuration.inMilliseconds;

  TabPose poseOf(TabPartKind kind) =>
      tabPose(kind, role, now, side: side, hasOldPicture: hasOldPicture);
}

class TabSlotScope extends InheritedWidget {
  const TabSlotScope({super.key, required this.slot, required super.child});

  final TabSlot slot;

  static TabSlot? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TabSlotScope>()?.slot;

  @override
  bool updateShouldNotify(TabSlotScope old) => slot != old.slot;
}

/// A piece of a tab that moves on its own when tabs change; just
/// its [child] outside a `TabSlide`. [TabPart.sliver] is for slivers.
class TabPart extends StatelessWidget {
  const TabPart(this.kind, {super.key, required this.child})
    : _isSliver = false;

  const TabPart.sliver(this.kind, {super.key, required this.child})
    : _isSliver = true;

  final TabPartKind kind;
  final Widget child;
  final bool _isSliver;

  @override
  Widget build(BuildContext context) {
    final slot = TabSlotScope.maybeOf(context);
    if (slot == null) return child;
    return AnimatedBuilder(
      animation: slot.animation,
      child: child,
      builder: (context, child) {
        final pose = slot.poseOf(kind);
        if (_isSliver) {
          return SliverOpacity(
            opacity: pose.opacity,
            sliver: _SliverShift(offset: Offset(pose.dx, 0), child: child!),
          );
        }
        return Opacity(
          opacity: pose.opacity,
          child: Transform.translate(
            offset: Offset(pose.dx, 0),
            child: _Reveal(amount: pose.reveal, side: slot.side, child: child!),
          ),
        );
      },
    );
  }
}

/// Uncovers its child from one [side] (1 is the right), with a soft edge. No
/// layer once [amount] is 1.
class _Reveal extends SingleChildRenderObjectWidget {
  const _Reveal({
    required this.amount,
    required this.side,
    required Widget super.child,
  });

  final double amount;
  final double side;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReveal(amount, side);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderReveal).update(amount, side);
}

class _RenderReveal extends RenderProxyBox {
  _RenderReveal(this._amount, this._side);

  double _amount;
  double _side;

  /// How wide the edge is, in widths of the child.
  static const _edge = 0.4;

  void update(double amount, double side) {
    if (amount == _amount && side == _side) return;
    final hadLayer = alwaysNeedsCompositing;
    _amount = amount;
    _side = side;
    if (hadLayer != alwaysNeedsCompositing) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => _amount < 1;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_amount >= 1) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    final end = _amount * (1 + _edge);
    final gradient = LinearGradient(
      begin: Alignment(_side * (1 - 2 * (end - _edge)), 0),
      end: Alignment(_side * (1 - 2 * end), 0),
      colors: const [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
    );
    final mask = (layer as ShaderMaskLayer?) ?? ShaderMaskLayer();
    mask
      ..shader = gradient.createShader(Offset.zero & size)
      ..maskRect = offset & size
      ..blendMode = BlendMode.dstIn;
    layer = mask;
    context.pushLayer(mask, super.paint, offset);
  }
}

/// Paints a sliver away from its place.
class _SliverShift extends SingleChildRenderObjectWidget {
  const _SliverShift({required this.offset, required Widget super.child});

  final Offset offset;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderShift(offset);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderShift).shift = offset;
}

class _RenderShift extends RenderProxySliver {
  _RenderShift(this._shift);

  Offset _shift;
  set shift(Offset value) {
    if (value == _shift) return;
    _shift = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      super.paint(context, offset + _shift);
}

/// Tells the `TabSlide` that the page below it is made of
/// [TabPart]s.
class TabParts extends StatefulWidget {
  const TabParts({super.key, required this.child});

  final Widget child;

  @override
  State<TabParts> createState() => _TabPartsState();
}

class _TabPartsState extends State<TabParts> {
  TabSlot? _slot;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final slot = TabSlotScope.maybeOf(context);
    if (slot == _slot) return;
    _slot?.parts--;
    slot?.parts++;
    _slot = slot;
  }

  @override
  void dispose() {
    _slot?.parts--;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
