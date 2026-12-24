import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/blurred_cover.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// The picture of a `TabHero`: a title's banner in its own colors, fading into the page; its
/// cover when it has none, blurred or, with [sharpCover], as it is.
class TabPicture extends StatelessWidget {
  const TabPicture({super.key, required this.media, this.sharpCover = false});

  final Media media;
  final bool sharpCover;

  /// The width a banner or a sharp cover is decoded at.
  static const int _decodeWidth = 1900;

  static bool _isBlurred(Media media, bool sharpCover) =>
      media.bannerImage == null && media.bestCover != null && !sharpCover;

  /// What the picture of [media] is drawn from, to load it beforehand.
  static ImageProvider? imageOf(Media media, {bool sharpCover = false}) {
    final url = media.bannerImage ?? media.bestCover;
    if (url == null || url.isEmpty) return null;
    return ResizeImage(
      CachedNetworkImageProvider(url),
      width: _isBlurred(media, sharpCover)
          ? BlurredCover.bakeWidth
          : _decodeWidth,
    );
  }

  /// How it darkens from top to bottom.
  static const _shade = (stops: [0.0, 0.45, 1.0], alphas: [0.55, 0.18, 1.0]);

  @override
  Widget build(BuildContext context) {
    final banner = media.bannerImage;
    final cover = media.bestCover;
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Ends a little above the shade, whose last row may be see-through.
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: _isBlurred(media, sharpCover)
                ? BlurredCover(imageUrl: cover!)
                : MediaCover(
                    imageUrl: banner ?? cover,
                    // Faces are in the upper half of most covers.
                    alignment: banner == null
                        ? const Alignment(0, -0.5)
                        : Alignment.center,
                    borderRadius: 0,
                    decodeWidth: _decodeWidth,
                    hero: false,
                  ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: _shade.stops,
                colors: [
                  for (final alpha in _shade.alphas)
                    AppTheme.amoledBlack.withValues(alpha: alpha),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
