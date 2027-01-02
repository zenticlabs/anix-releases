import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row_line.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_step_button.dart';
import 'package:flutter/material.dart';

/// "Undo" beside a line of a title. The row takes the tap, on a larger place
/// than this one: [boxKey] tells where it is.
class MyListUndoPill extends StatelessWidget {
  const MyListUndoPill(
    this.onUndo, {
    super.key,
    this.boxKey,
    this.isBare = false,
  });

  final VoidCallback onUndo;
  final Key? boxKey;

  /// Only its words, in the place of a cover's name.
  final bool isBare;

  /// Whether a tap on the screen's [point] is for the pill with [boxKey]. It
  /// is lower than a finger: what falls just beside it counts too.
  static bool isHit(GlobalKey boxKey, Offset point) {
    final box = boxKey.currentContext?.findRenderObject();
    return box is RenderBox &&
        (box.localToGlobal(Offset.zero) & box.size).inflate(12).contains(point);
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: AppMotion.of(context, const Duration(milliseconds: 280)),
    curve: const Interval(0.3, 1, curve: MyListStepButton.curve),
    builder: (context, t, child) => Opacity(
      opacity: t.clamp(0, 1),
      child: Transform.translate(
        offset: Offset(6 * (1 - t), 0),
        child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
      ),
    ),
    child: Semantics(
      button: true,
      onTap: onUndo,
      child: Padding(
        padding: EdgeInsets.only(left: isBare ? 0 : 10),
        child: CustomPaint(
          key: boxKey,
          painter: isBare ? null : const _PillPainter(),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isBare ? 0 : 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  AppIcons.undo,
                  size: 14,
                  color: HorizonColors.accent,
                ),
                const SizedBox(width: 5),
                Text(
                  context.l10n.undo,
                  style: MyListRowLine.style.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: HorizonColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Taller than its line without taking room from it: the row stays as it is.
class _PillPainter extends CustomPainter {
  const _PillPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromLTRB(0, -3, size.width, size.height + 3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, Radius.circular(box.height / 2)),
      Paint()..color = HorizonColors.controlRaised,
    );
  }

  @override
  bool shouldRepaint(_PillPainter old) => false;
}
