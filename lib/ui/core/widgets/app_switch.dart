import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The app's switch: off is only an outline with a small grey thumb, on a filled accent track with a larger white thumb. Smaller
/// than Material's (40 x 24) and flat. A null [onChanged] shows it disabled.
/// Usually sits in an [AppSwitchTile], which gives the whole row the tap.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  static const double width = 40;
  static const double height = 24;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final enabled = onChanged != null;
    final duration = AppMotion.of(context, AppMotion.pill);
    final thumb = value ? 16.0 : 12.0;
    final track = AnimatedContainer(
      duration: duration,
      curve: Curves.easeOut,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: value ? primary : Colors.transparent,
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(
          color: value ? primary : AppTheme.switchOffOutline,
          width: 1.5,
        ),
      ),
      child: AnimatedAlign(
        duration: duration,
        curve: Curves.easeOut,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: value ? 2.5 : 4.5),
          child: AnimatedContainer(
            duration: duration,
            width: thumb,
            height: thumb,
            decoration: BoxDecoration(
              color: value ? Colors.white : AppTheme.textMuted,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
    return Semantics(
      toggled: value,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Opacity(opacity: enabled ? 1 : 0.45, child: track),
          ),
        ),
      ),
    );
  }
}
