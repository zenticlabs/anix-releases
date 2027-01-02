import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_step_button.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// A row that gives as a whole under the finger, and lets go once it scrolls.
class MyListPress extends StatefulWidget {
  const MyListPress({super.key, this.isEnabled = true, required this.child});

  final bool isEnabled;
  final Widget child;

  /// What a pressed row shrinks to.
  static const double scale = 0.97;

  @override
  State<MyListPress> createState() => _MyListPressState();
}

class _MyListPressState extends State<MyListPress> {
  Offset? _down;

  void _set(Offset? down) {
    if ((down == null) != (_down == null)) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (event) => _set(event.position),
    onPointerMove: (event) {
      final down = _down;
      if (down != null && (event.position - down).distance > kTouchSlop / 2) {
        _set(null);
      }
    },
    onPointerUp: (_) => _set(null),
    onPointerCancel: (_) => _set(null),
    child: AnimatedScale(
      scale: _down == null || !widget.isEnabled ? 1 : MyListPress.scale,
      duration: AppMotion.of(context, const Duration(milliseconds: 140)),
      curve: MyListStepButton.curve,
      child: widget.child,
    ),
  );
}
