import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:flutter/material.dart';

/// An `IndexedStack` that blends one opaque page into the next when [index]
/// changes. The page being left stays fully drawn under (or over) the new
/// one, so the screen never dips to black in between. Just switches with
/// reduced motion.
class TabCrossFade extends StatefulWidget {
  const TabCrossFade({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<TabCrossFade> createState() => _TabCrossFadeState();
}

class _TabCrossFadeState extends State<TabCrossFade>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, value: 1);
  late final _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );

  /// The page being left, until the new one covers it.
  int? _leaving;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status.isCompleted && _leaving != null) {
        setState(() => _leaving = null);
      }
    });
  }

  @override
  void didUpdateWidget(TabCrossFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    final duration = AppMotion.of(context, AppMotion.tab);
    if (duration == Duration.zero) {
      _leaving = null;
      _controller.value = 1;
      return;
    }
    _leaving = oldWidget.index;
    _controller
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Only the upper of the two pages changes opacity: the one below shows
  /// through it.
  Animation<double> _opacityOf(int index) {
    final leaving = _leaving;
    if (leaving == null) return kAlwaysCompleteAnimation;
    if (index == widget.index && index > leaving) return _progress;
    if (index == leaving && index > widget.index) {
      return ReverseAnimation(_progress);
    }
    return kAlwaysCompleteAnimation;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final (index, child) in widget.children.indexed)
          IgnorePointer(
            ignoring: index != widget.index,
            // Hidden tabs keep their state but stop their animations and
            // timers that follow TickerMode (Explore's spotlight), and leave
            // the accessibility tree, which is sent whole on every frame of a
            // scroll while any accessibility service is on.
            child: TickerMode(
              enabled: index == widget.index || index == _leaving,
              child: Visibility(
                visible: index == widget.index || index == _leaving,
                maintainState: true,
                maintainAnimation: true,
                maintainSize: true,
                child: FadeTransition(opacity: _opacityOf(index), child: child),
              ),
            ),
          ),
      ],
    );
  }
}
