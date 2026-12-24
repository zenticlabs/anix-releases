import 'package:anix/ui/core/tabs/tab_hero.dart';
import 'package:anix/ui/core/tabs/tab_part.dart';
import 'package:anix/ui/core/tabs/tab_pose.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The main tabs, of which one shows at a time. The page that opens comes from
/// its side and settles like a spring, while its picture uncovers over the old
/// one ([tabPose]); one still loading has no [TabPart]s and only blends in.
/// Hidden pages keep their state with their tickers off: what moves by itself
/// (Explore's top) stops there.
class TabSlide extends StatefulWidget {
  const TabSlide({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<TabSlide> createState() => _TabSlideState();
}

class _TabSlideState extends State<TabSlide>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, value: 1);
  late final _slots = [for (final _ in widget.children) TabSlot(_controller)];

  int? _leaving;
  bool _hasOldPicture = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status.isCompleted && _leaving != null) {
        setState(() {
          _leaving = null;
          _settle();
        });
      }
    });
  }

  void _settle() {
    for (final slot in _slots) {
      slot.role = TabRole.still;
    }
  }

  @override
  void didUpdateWidget(TabSlide oldWidget) {
    super.didUpdateWidget(oldWidget);
    final from = oldWidget.index;
    final to = widget.index;
    if (from == to) return;
    _settle();
    _hasOldPicture = _slots[from].hasParts && _slots[to].hasParts;
    final duration = AppMotion.of(context, tabMoveDuration);
    if (duration == Duration.zero) {
      _leaving = null;
      _controller.value = 1;
      return;
    }
    for (final (index, role) in [
      (from, TabRole.leaving),
      (to, TabRole.entering),
    ]) {
      _slots[index]
        ..role = role
        ..hasOldPicture = _hasOldPicture
        ..side = to > from ? 1 : -1;
    }
    _leaving = from;
    _controller
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leaving = _leaving;
    final hasOldPicture = leaving != null && _hasOldPicture;
    final black = [
      AppTheme.amoledBlack.withValues(alpha: 0),
      AppTheme.amoledBlack,
    ];
    final pictureEnd =
        TabHero.heightOf(context) / MediaQuery.sizeOf(context).height;
    // The page that comes in is always the one on top.
    final order = [
      for (var i = 0; i < widget.children.length; i++)
        if (i != widget.index && i != leaving) i,
      ?leaving,
      widget.index,
    ];
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final index in order)
          IgnorePointer(
            key: ValueKey(index),
            ignoring: index != widget.index,
            child: TickerMode(
              enabled: index == widget.index || index == leaving,
              child: Visibility(
                visible: index == widget.index || index == leaving,
                maintainState: true,
                maintainAnimation: true,
                maintainSize: true,
                child: _PageBlend(
                  slot: _slots[index],
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppTheme.amoledBlack,
                      // Black only from the picture's lower edge down.
                      gradient: hasOldPicture && index == widget.index
                          ? LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [pictureEnd * 0.85, pictureEnd],
                              colors: black,
                            )
                          : null,
                    ),
                    child: TabSlotScope(
                      slot: _slots[index],
                      child: widget.children[index],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Blends a page in as a whole.
class _PageBlend extends StatelessWidget {
  const _PageBlend({required this.slot, required this.child});

  final TabSlot slot;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: slot.animation,
    child: RepaintBoundary(child: child),
    builder: (context, child) => Opacity(
      opacity: slot.role == TabRole.entering ? tabBlendAt(slot.now) : 1,
      child: child,
    ),
  );
}
