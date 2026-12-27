import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// A character's picture as someone's avatar on the example card; a plain
/// person while it loads or when there is none.
class OnboardingAvatar extends StatelessWidget {
  const OnboardingAvatar({super.key, required this.imageUrl});

  final String? imageUrl;

  static const double size = 44;

  /// [url] decoded at the avatar's size.
  static ImageProvider imageOf(BuildContext context, String url) => ResizeImage(
    CachedNetworkImageProvider(url),
    width: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
  );

  static const Widget _placeholder = Icon(
    AppIcons.personFilled,
    size: 22,
    color: AppTheme.textSecondary,
  );

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.borderSubtle,
        border: Border.all(color: AppTheme.surfaceElevated, width: 2),
      ),
      child: ClipOval(
        child: url == null
            ? _placeholder
            : Image(
                image: imageOf(context, url),
                fit: BoxFit.cover,
                // The pictures are portraits, with the face at the top.
                alignment: Alignment.topCenter,
                excludeFromSemantics: true,
                frameBuilder: (_, child, frame, _) =>
                    frame == null ? _placeholder : child,
                errorBuilder: (_, _, _) => _placeholder,
              ),
      ),
    );
  }
}
