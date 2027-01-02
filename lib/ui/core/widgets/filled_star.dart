import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A star filled from its foot up to [share] (0–1) of its height, as a score
/// is a part of its maximum.
class FilledStar extends StatelessWidget {
  const FilledStar({super.key, required this.share, required this.size});

  final double share;
  final double size;

  /// The empty edge of the glyph, above and below the star.
  static const double _edge = 0.09;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.bottomCenter,
    children: [
      Icon(
        AppIcons.star,
        size: size,
        color: Colors.white.withValues(alpha: 0.24),
      ),
      ClipRect(
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: _edge + share.clamp(0.0, 1.0) * (1 - 2 * _edge),
          child: Icon(AppIcons.star, size: size, color: AppTheme.scoreAmber),
        ),
      ),
    ],
  );
}
