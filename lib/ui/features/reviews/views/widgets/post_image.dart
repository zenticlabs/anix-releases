import 'dart:math' as math;

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// A picture in someone's post, at most as wide as the text. A tap opens it
/// whole; one that doesn't load is a link to it.
class PostImage extends StatelessWidget {
  const PostImage({
    super.key,
    required this.url,
    required this.maxWidth,
    required this.onOpen,
    required this.onOpenUrl,
    this.width,
  });

  final String url;

  /// The room there is for it.
  final double maxWidth;

  /// The size its author gave it; null is its own.
  final double? width;
  final VoidCallback onOpen;
  final ValueChanged<String> onOpenUrl;

  static const double _maxHeight = 440;

  @override
  Widget build(BuildContext context) {
    final asked = width;
    final shownWidth = asked == null ? null : math.min(asked, maxWidth);
    final decoded =
        (shownWidth ?? maxWidth) * MediaQuery.devicePixelRatioOf(context);
    return Semantics(
      button: true,
      image: true,
      label: context.l10n.reviewImage,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: _maxHeight),
        child: CachedNetworkImage(
          imageUrl: url,
          width: shownWidth,
          fit: BoxFit.contain,
          memCacheWidth: decoded.ceil(),
          fadeInDuration: const Duration(milliseconds: 120),
          fadeOutDuration: Duration.zero,
          imageBuilder: (context, image) => GestureDetector(
            onTap: onOpen,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image(image: image, width: shownWidth),
            ),
          ),
          placeholder: (context, _) => Container(
            width: shownWidth ?? maxWidth,
            height: math.min(shownWidth ?? maxWidth, 160),
            decoration: BoxDecoration(
              color: AppTheme.surfaceBase,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          errorWidget: (context, _, _) => TextButton(
            onPressed: () => onOpenUrl(url),
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              padding: EdgeInsets.zero,
            ),
            child: Text(context.l10n.reviewImage),
          ),
        ),
      ),
    );
  }
}
