import 'package:anix/ui/core/tabs/over_picture.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A boxed icon at the right of a main tab's header.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.showDot = false,
  });

  final Widget icon;
  final String tooltip;
  final VoidCallback onPressed;

  /// Marks that something is set behind it.
  final bool showDot;

  static const double iconSize = 20;

  /// The box, also for a header button that opens a menu.
  static final ButtonStyle style = IconButton.styleFrom(
    backgroundColor: AppTheme.surfaceElevated,
    side: const BorderSide(color: AppTheme.borderSubtle),
    foregroundColor: AppTheme.textPrimary,
    fixedSize: const Size(40, 40),
    minimumSize: const Size(40, 40),
    padding: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );

  /// On a picture: round and dark, as on the profile.
  static final ButtonStyle _scrimStyle = IconButton.styleFrom(
    backgroundColor: AppTheme.amoledBlack.withValues(alpha: 0.65),
    foregroundColor: AppTheme.textPrimary,
    fixedSize: const Size(40, 40),
    minimumSize: const Size(40, 40),
    padding: EdgeInsets.zero,
    shape: const CircleBorder(),
  );

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      IconButton.filledTonal(
        onPressed: onPressed,
        icon: icon,
        iconSize: iconSize,
        tooltip: tooltip,
        style: OverPicture.of(context) ? _scrimStyle : style,
      ),
      if (showDot)
        Positioned(
          right: 8,
          top: 8,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary,
              shape: BoxShape.circle,
            ),
          ),
        ),
    ],
  );
}
