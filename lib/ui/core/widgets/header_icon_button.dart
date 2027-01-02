import 'package:anix/ui/core/tabs/header_capsule.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A round button at the right of a main tab's header; in a [HeaderCapsule],
/// just the icon.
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

  static const double _side = 44;

  static ButtonStyle _style({required bool isInCapsule}) =>
      IconButton.styleFrom(
        backgroundColor: isInCapsule
            ? Colors.transparent
            : AppTheme.surfaceCard,
        foregroundColor: AppTheme.textPrimary,
        fixedSize: const Size.square(_side),
        minimumSize: const Size.square(_side),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const CircleBorder(),
      );

  @override
  Widget build(BuildContext context) {
    final isInCapsule = HeaderCapsule.isAround(context);
    final button = _button(context, isInCapsule);
    if (isInCapsule) return button;
    return Padding(padding: const EdgeInsets.only(right: 4), child: button);
  }

  Widget _button(BuildContext context, bool isInCapsule) => Stack(
    children: [
      IconButton.filledTonal(
        onPressed: onPressed,
        icon: icon,
        iconSize: 21,
        tooltip: tooltip,
        style: _style(isInCapsule: isInCapsule),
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
