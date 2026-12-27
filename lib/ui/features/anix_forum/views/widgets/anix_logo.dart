import 'package:flutter/material.dart';

/// The app's icon, beside what AniX itself says.
class AniXLogo extends StatelessWidget {
  const AniXLogo({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.32),
      child: Image.asset(
        'assets/images/anix_logo.webp',
        width: size,
        height: size,
      ),
    ),
  );
}
