import 'package:flutter/material.dart';

/// Gives a tab the theme's secondary color while it shows manga.
class MangaAccentScope extends StatelessWidget {
  const MangaAccentScope({
    super.key,
    required this.isManga,
    required this.child,
  });

  final bool isManga;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Anime gets one too: coming and going, it would start [child] over.
    if (!isManga) return Theme(data: theme, child: child);
    final scheme = theme.colorScheme;
    final focused = theme.inputDecorationTheme.focusedBorder;
    return Theme(
      data: theme.copyWith(
        colorScheme: scheme.copyWith(
          primary: scheme.secondary,
          onPrimary: scheme.onSecondary,
        ),
        textSelectionTheme: theme.textSelectionTheme.copyWith(
          cursorColor: scheme.secondary,
          selectionHandleColor: scheme.secondary,
          selectionColor: scheme.secondary.withValues(alpha: 0.4),
        ),
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(
          focusedBorder: focused?.copyWith(
            borderSide: focused.borderSide.copyWith(color: scheme.secondary),
          ),
        ),
      ),
      child: child,
    );
  }
}
