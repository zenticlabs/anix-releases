import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The title's genres as flat pills tinted with the cover [accent].
class MediaDetailGenreChips extends StatelessWidget {
  const MediaDetailGenreChips({
    super.key,
    required this.genres,
    required this.accent,
  });

  final List<String> genres;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final fill = Color.alphaBlend(
      accent.withValues(alpha: 0.16),
      AppTheme.surfaceElevated,
    );
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final genre in genres)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              genre,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
      ],
    );
  }
}
