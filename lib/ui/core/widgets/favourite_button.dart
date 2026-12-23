import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:flutter/material.dart';

/// The heart that adds a title or character to the viewer's AniList favourites.
class FavouriteButton extends StatelessWidget {
  const FavouriteButton({
    super.key,
    required this.isFavourite,
    required this.onPressed,
  });

  /// Null while it isn't known: the heart waits, disabled.
  final bool? isFavourite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isOn = isFavourite ?? false;
    return IconButton(
      onPressed: isFavourite == null ? null : onPressed,
      isSelected: isOn,
      tooltip: isOn ? context.l10n.favoriteRemove : context.l10n.favoriteAdd,
      icon: AnimatedSwitcher(
        duration: AppMotion.of(context, AppMotion.pill),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isOn ? AppIcons.heart : AppIcons.heartOutline,
          key: ValueKey(isOn),
          color: isOn ? Theme.of(context).colorScheme.error : null,
        ),
      ),
    );
  }
}
