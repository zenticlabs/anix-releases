import 'dart:async';
import 'dart:math' as math;

import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// One tab of the list. Its count is null until the list is known;
/// [opensMore] marks the one that holds all of
/// the viewer's own lists.
typedef MyListTab = ({String label, int? count, bool opensMore});

/// The lists in a row, with a white pill that slides under the open one.
class MyListTabs extends StatefulWidget {
  const MyListTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelect,
  });

  final List<MyListTab> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  State<MyListTabs> createState() => MyListTabsState();
}

class MyListTabsState extends State<MyListTabs> {
  /// The room over the pill, which takes the finger too.
  static const _above = 10.0;
  static const _pillHeight = 36.0;
  static const _margin = 20.0;
  static const _gap = 4.0;
  static const _inset = 13.0;
  static const _countGap = 5.0;
  static const _arrow = 16.0;
  static const _slide = Duration(milliseconds: 260);
  static const _curve = Cubic(0.23, 1, 0.32, 1);

  // The styles are measured, so nothing may be inherited.
  static const _labelStyle = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.25,
    height: 1.2,
    fontFeatures: AppTheme.tabularFigures,
  );
  static final _countStyle = _labelStyle.copyWith(fontSize: 12.5);

  final _scroll = ScrollController();

  int? _glowing;
  Color _glowColor = HorizonColors.finish;
  int _glows = 0;

  @override
  void didUpdateWidget(MyListTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected ||
        !listEquals(
          [for (final tab in oldWidget.tabs) tab.label],
          [for (final tab in widget.tabs) tab.label],
        )) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _center());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double _widthOf(String text, TextStyle style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width.ceilToDouble();
  }

  /// Where each tab starts and how wide it is.
  List<({double left, double width})> _places(TextScaler scaler) {
    final places = <({double left, double width})>[];
    var left = _margin;
    for (final (i, tab) in widget.tabs.indexed) {
      final width =
          _inset * 2 +
          _widthOf(tab.label, _labelStyle, scaler) +
          (i == widget.selected && tab.count != null
              ? _countGap + _widthOf('${tab.count}', _countStyle, scaler)
              : 0) +
          (tab.opensMore ? _arrow : 0);
      places.add((left: left, width: width));
      left += width + _gap;
    }
    return places;
  }

  void _center() {
    if (!mounted || !_scroll.hasClients || widget.selected < 0) return;
    final place = _places(MediaQuery.textScalerOf(context))[widget.selected];
    final position = _scroll.position;
    _move(
      (place.left + place.width / 2 - position.viewportDimension / 2).clamp(
        0,
        position.maxScrollExtent,
      ),
    );
  }

  void _move(double to) {
    if (MediaQuery.disableAnimationsOf(context)) return _scroll.jumpTo(to);
    unawaited(_scroll.animateTo(to, duration: _slide, curve: Curves.easeOut));
  }

  /// Brings the first tabs back in sight and answers where the middle of
  /// [index]'s will be on the screen.
  Offset? reveal(int index) {
    final box = context.findRenderObject();
    if (box is! RenderBox || index < 0 || !_scroll.hasClients) return null;
    _move(0);
    final place = _places(MediaQuery.textScalerOf(context))[index];
    return box.localToGlobal(
      Offset(
        math.min(place.left + place.width / 2, box.size.width - 20),
        (_above + box.size.height) / 2,
      ),
    );
  }

  /// Lights [index]'s tab up for a moment: a title has just arrived.
  void glow(int index, Color color) => setState(() {
    _glowing = index;
    _glowColor = color;
    _glows++;
  });

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final places = _places(scaler);
    final open = widget.selected < 0 ? null : places[widget.selected];
    final time = AppMotion.of(context, _slide);
    final pill = math.max(_pillHeight, scaler.scale(16.2) + 14);
    return SizedBox(
      height: _above + pill,
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: places.last.left + places.last.width + _margin,
          child: Stack(
            children: [
              if (open != null)
                AnimatedPositioned(
                  duration: time,
                  curve: _curve,
                  left: open.left,
                  width: open.width,
                  top: _above,
                  height: pill,
                  child: const DecoratedBox(
                    decoration: ShapeDecoration(
                      color: HorizonColors.text,
                      shape: StadiumBorder(),
                    ),
                  ),
                ),
              for (final (i, tab) in widget.tabs.indexed)
                AnimatedPositioned(
                  key: ValueKey(i),
                  duration: time,
                  curve: _curve,
                  left: places[i].left,
                  width: places[i].width,
                  top: 0,
                  bottom: 0,
                  child: _tab(context, i, tab),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int index, MyListTab tab) {
    final isSelected = index == widget.selected;
    final color = isSelected ? HorizonColors.page : HorizonColors.textSoft;
    final label = AnimatedDefaultTextStyle(
      duration: AppMotion.of(context, const Duration(milliseconds: 200)),
      style: _labelStyle.copyWith(color: color),
      child: Text(tab.label, maxLines: 1, softWrap: false),
    );
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onSelect(index),
        // The width of the open tab is reached a moment later.
        child: OverflowBox(
          maxWidth: double.infinity,
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: _inset, top: _above),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (index == _glowing && !isSelected)
                  _Glow(
                    key: ValueKey(_glows),
                    color: _glowColor,
                    label: tab.label,
                    style: _labelStyle,
                  )
                else
                  label,
                if (isSelected && tab.count != null) ...[
                  const SizedBox(width: _countGap),
                  Text(
                    '${tab.count}',
                    style: _countStyle.copyWith(color: HorizonColors.textFaint),
                  ),
                ],
                if (tab.opensMore)
                  Padding(
                    padding: const EdgeInsets.only(left: 2),
                    child: MyListIcon(
                      MyListGlyph.down,
                      size: _arrow,
                      color: color,
                      line: 2,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({
    super.key,
    required this.color,
    required this.label,
    required this.style,
  });

  final Color color;
  final String label;
  final TextStyle style;

  static final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.09), weight: 22),
    TweenSequenceItem(tween: Tween(begin: 1.09, end: 1), weight: 38),
    TweenSequenceItem(tween: ConstantTween(1), weight: 40),
  ]);

  static final _light = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 22),
    TweenSequenceItem(tween: ConstantTween(1), weight: 38),
    TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 40),
  ]);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 1100),
    curve: Curves.easeOut,
    builder: (context, t, _) => Transform.scale(
      scale: MediaQuery.disableAnimationsOf(context) ? 1 : _scale.transform(t),
      // In place of the inherited style, as the label it stands for: joined to
      // it, the text would sit lower.
      child: DefaultTextStyle(
        style: style.copyWith(
          color: Color.lerp(HorizonColors.textSoft, color, _light.transform(t)),
        ),
        child: Text(label, maxLines: 1, softWrap: false),
      ),
    ),
  );
}
