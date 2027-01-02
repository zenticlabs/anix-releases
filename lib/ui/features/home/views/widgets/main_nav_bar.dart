import 'dart:math' as math;

import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:flutter/material.dart';

/// The bottom bar: four icons, the open tab's with its name beside it. It
/// never changes size. Floating, it wears the colors of the List's
/// "Anime | Manga", and one pill runs to the tab that opens; fixed, it has the
/// page's ground and no shape.
///
/// One movement for all of it, inside a box of a fixed size: while tabs change
/// nothing around it is laid out or drawn again because of it.
class MainNavBar extends StatefulWidget {
  const MainNavBar({
    super.key,
    required this.style,
    required this.index,
    required this.onSelected,
    required this.names,
    required this.unread,
  });

  final AppNavStyle style;
  final int index;
  final ValueChanged<int> onSelected;
  final List<String> names;

  /// What the Feed's count says; null for none.
  final String? unread;

  @override
  State<MainNavBar> createState() => _MainNavBarState();
}

class _MainNavBarState extends State<MainNavBar>
    with SingleTickerProviderStateMixin {
  static const _icons = [
    (AppIcons.navListOutline, AppIcons.navList),
    (AppIcons.navExploreOutline, AppIcons.navExplore),
    (AppIcons.navFeedOutline, AppIcons.navFeed),
    (AppIcons.person, AppIcons.personFilled),
  ];

  late final _controller = AnimationController(vsync: this, value: 1);

  /// How open each tab was when the last change began: a tap may come before
  /// the last one has settled.
  late List<double> _from = [
    for (var i = 0; i < _icons.length; i++) i == widget.index ? 1 : 0,
  ];

  bool get _isFloating => widget.style == AppNavStyle.floating;

  // The widths of a tab and of the open one: always the same sum.
  double get _slot => _isFloating ? 60 : 70;
  double get _openSlot => _isFloating ? 108 : 116;
  double get _iconSize => _isFloating ? 24 : 26;

  /// How open a tab is, 0 to 1, on the way to [index] being the open one.
  double _openness(int tab, int index) {
    final moved = Curves.easeOutCubic.transform(_controller.value);
    final to = tab == index ? 1 : 0;
    return _from[tab] + (to - _from[tab]) * moved;
  }

  /// Where the pill is: on its way, it is as far as the tabs are open.
  double get _pillLeft {
    var left = 0.0;
    for (var i = 0; i < _icons.length; i++) {
      left += _slot * i * _openness(i, widget.index);
    }
    return left;
  }

  @override
  void didUpdateWidget(MainNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _from = [
      for (var i = 0; i < _icons.length; i++) _openness(i, oldWidget.index),
    ];
    _controller.duration = AppMotion.of(context, AppMotion.navBar);
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = math.max(MediaQuery.viewPaddingOf(context).bottom, 12.0);
    final width = _slot * 3 + _openSlot;
    // Fixed, the first and the last take taps up to the edges of the screen.
    final edge = _isFloating
        ? 0.0
        : math.max(0.0, (MediaQuery.sizeOf(context).width - width) / 2);
    final contents = [
      for (var i = 0; i < _icons.length; i++) (icon: _icon(i), name: _name(i)),
    ];
    final pill = _isFloating
        ? SizedBox(
            width: _openSlot,
            height: double.infinity,
            child: const DecoratedBox(
              decoration: ShapeDecoration(
                color: HorizonColors.controlSelected,
                shape: StadiumBorder(),
              ),
            ),
          )
        : null;
    final row = SizedBox(
      width: width + edge * 2,
      height: _isFloating ? AppTheme.navBarHeight - 8 : 54,
      child: AnimatedBuilder(
        animation: _controller,
        child: pill,
        builder: (context, pill) => Stack(
          children: [
            if (pill != null)
              Transform.translate(offset: Offset(_pillLeft, 0), child: pill),
            Row(
              children: [
                for (final (i, content) in contents.indexed)
                  _tab(i, content.icon, content.name, edge),
              ],
            ),
          ],
        ),
      ),
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: RepaintBoundary(
        child: _isFloating
            ? Padding(
                padding: EdgeInsets.only(bottom: bottom),
                child: Center(
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: const ShapeDecoration(
                      color: HorizonColors.control,
                      shape: StadiumBorder(),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: row,
                    ),
                  ),
                ),
              )
            : ColoredBox(
                // The List's ground is not the one of the tabs still to be
                // redesigned.
                color: widget.index == 0
                    ? HorizonColors.page
                    : AppTheme.amoledBlack,
                child: Padding(
                  padding: EdgeInsets.only(bottom: bottom),
                  child: row,
                ),
              ),
      ),
    );
  }

  Widget _tab(int i, Widget icon, Widget name, double edge) {
    final open = _openness(i, widget.index);
    return Semantics(
      key: ValueKey(i),
      button: true,
      selected: i == widget.index,
      label: widget.names[i],
      onTap: () => widget.onSelected(i),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onSelected(i),
        child: Padding(
          padding: EdgeInsets.only(
            left: i == 0 ? edge : 0,
            right: i == _icons.length - 1 ? edge : 0,
          ),
          child: SizedBox(
            width: _slot + (_openSlot - _slot) * open,
            height: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                if (open > 0)
                  ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: open,
                      child: Opacity(opacity: open, child: name),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _icon(int i) {
    final isOpen = i == widget.index;
    final (outline, filled) = _icons[i];
    Widget icon = Icon(
      isOpen ? filled : outline,
      size: _iconSize,
      color: isOpen
          ? HorizonColors.text
          : _isFloating
          ? HorizonColors.textSoft
          : HorizonColors.separator,
    );
    if (i == 2) {
      icon = Badge(
        isLabelVisible: widget.unread != null,
        backgroundColor: HorizonColors.accent,
        textColor: HorizonColors.page,
        label: Text(widget.unread ?? ''),
        child: icon,
      );
    }
    return icon;
  }

  Widget _name(int i) {
    // The Feed's count is over its icon's corner.
    final gap = i == 2 ? 14.0 : 8.0;
    return Padding(
      padding: EdgeInsets.only(left: gap),
      child: ConstrainedBox(
        // A long or large name gets smaller, never cut.
        constraints: BoxConstraints(maxWidth: _openSlot - _iconSize - gap - 8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            widget.names[i],
            maxLines: 1,
            softWrap: false,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: HorizonColors.text,
            ),
          ),
        ),
      ),
    );
  }
}
