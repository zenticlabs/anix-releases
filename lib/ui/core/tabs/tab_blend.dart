import 'dart:async';
import 'dart:ui' as ui;

import 'package:anix/ui/core/tabs/hidden_page.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// The main tabs, of which one shows at a time. A change is almost a cut:
/// nothing moves, the page that opens only melts over the old one.
///
/// At 120 Hz a frame has 8 ms, so a change does as little as it can: the new
/// page is drawn as it was left, under a picture of the old one that fades.
/// What a page does when it opens or closes (its tickers, what it says to a
/// screen reader) waits until all is at rest (`AppMotion.tabAtRest`). Hidden pages keep their
/// state with their tickers off: what moves by itself stops there.
class TabBlend extends StatefulWidget {
  const TabBlend({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<TabBlend> createState() => _TabBlendState();
}

class _TabBlendState extends State<TabBlend>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, value: 1);

  late final List<GlobalKey> _pages = [
    for (final _ in widget.children) GlobalKey(),
  ];

  /// The old page, over the new one until it has faded.
  ui.Image? _old;

  /// The page whose tickers run and that a screen reader reads.
  late int _awake = widget.index;
  Timer? _settling;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status.isCompleted) _dropOld();
    });
  }

  void _dropOld() {
    _old?.dispose();
    _old = null;
  }

  @override
  void didUpdateWidget(TabBlend oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _settling?.cancel();
    _dropOld();
    final duration = AppMotion.of(context, AppMotion.tab);
    if (duration == Duration.zero) {
      _awake = widget.index;
      _controller.value = 1;
      return;
    }
    _old = _pictureOf(oldWidget.index);
    _controller
      ..duration = duration
      ..forward(from: 0);
    _settling = Timer(
      AppMotion.tabAtRest,
      () => setState(() => _awake = widget.index),
    );
  }

  /// What [page] last drew; null before it ever did.
  ui.Image? _pictureOf(int page) {
    final drawn = _pages[page].currentContext?.findRenderObject();
    if (drawn is! RenderRepaintBoundary) return null;
    // Only debug builds refuse a page that is about to be drawn again.
    var isStale = false;
    assert(() {
      isStale = drawn.debugNeedsPaint;
      return true;
    }());
    if (isStale) return null;
    return drawn.toImageSync(
      pixelRatio: MediaQuery.devicePixelRatioOf(context),
    );
  }

  @override
  void dispose() {
    _settling?.cancel();
    _dropOld();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      foregroundPainter: _Melt(_controller, () => _old),
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final (i, page) in widget.children.indexed)
            HiddenPage(
              key: ValueKey(i),
              isHidden: i != widget.index,
              child: ExcludeSemantics(
                excluding: i != _awake,
                child: TickerMode(
                  enabled: i == _awake,
                  child: RepaintBoundary(
                    key: _pages[i],
                    child: ColoredBox(color: AppTheme.amoledBlack, child: page),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// The old page fading over the new one.
class _Melt extends CustomPainter {
  _Melt(this.progress, this.old) : super(repaint: progress);

  final Animation<double> progress;
  final ui.Image? Function() old;

  @override
  void paint(Canvas canvas, Size size) {
    final image = old();
    if (image == null) return;
    // It begins half gone: the first frame already answers the tap.
    final left = 0.5 * (1 - Curves.easeOut.transform(progress.value));
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint()..color = Color.fromRGBO(0, 0, 0, left),
    );
  }

  @override
  bool shouldRepaint(_Melt old) => false;
}
