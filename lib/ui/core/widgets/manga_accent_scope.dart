import 'package:flutter/material.dart';

/// Gives a tab the theme's secondary color while it shows manga, like the
/// manga side of `MediaTypeSelector`.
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
    if (!isManga) return child;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Theme(
      data: theme.copyWith(
        colorScheme: scheme.copyWith(
          primary: scheme.secondary,
          onPrimary: scheme.onSecondary,
        ),
      ),
      child: child,
    );
  }
}
