import 'dart:math' as math;

import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One side of a [MyListKey]; [color] is its text's once picked.
/// With an [icon], [label] is only for screen readers.
typedef MyListKeySide = ({String label, Color color, MyListGlyph? icon});

/// Choices side by side, one of them always picked: the key of the sheets of
/// the list, like the one of anime and manga over it.
class MyListKey extends StatelessWidget {
  const MyListKey({
    super.key,
    required this.sides,
    required this.picked,
    required this.onPick,
    required this.semanticsLabel,
    this.isWide = false,
    this.background = HorizonColors.control,
  });

  final List<MyListKeySide> sides;
  final int picked;
  final ValueChanged<int> onPick;

  /// What the choice is about, for screen readers.
  final String semanticsLabel;

  /// Takes all the width, in equal parts.
  final bool isWide;
  final Color background;

  static const double _edge = 4;
  static const double _sidePadding = 13;
  static const double _iconSize = 20;
  static const TextStyle labelStyle = TextStyle(
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static double heightOf(TextScaler scaler) =>
      math.max(48, scaler.scale(14) * 1.3 + 2 * _edge + 16);

  /// What its labels take besides themselves.
  static double extraWidth(int sides) => 2 * _edge + sides * 2 * _sidePadding;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: semanticsLabel,
    child: Container(
      height: heightOf(MediaQuery.textScalerOf(context)),
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: isWide ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, side) in sides.indexed)
            isWide
                ? Expanded(child: _side(context, i, side))
                : Flexible(child: _side(context, i, side)),
        ],
      ),
    ),
  );

  Widget _side(BuildContext context, int i, MyListKeySide side) {
    final isPicked = i == picked;
    return Semantics(
      button: true,
      selected: isPicked,
      label: side.icon == null ? null : side.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (isPicked) return;
          HapticFeedback.selectionClick();
          onPick(i);
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            i == 0 ? _edge : 0,
            _edge,
            i == sides.length - 1 ? _edge : 0,
            _edge,
          ),
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.pill),
            padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
            decoration: ShapeDecoration(
              color: isPicked ? HorizonColors.controlSelected : background,
              shape: const StadiumBorder(),
            ),
            child: Center(
              widthFactor: 1,
              child: switch (side.icon) {
                final icon? => MyListIcon(
                  icon,
                  size: _iconSize,
                  color: isPicked ? side.color : HorizonColors.textSoft,
                ),
                null => Text(
                  side.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle.copyWith(
                    color: isPicked ? side.color : HorizonColors.textSoft,
                  ),
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}
