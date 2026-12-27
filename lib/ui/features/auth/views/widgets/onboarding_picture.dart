import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/tabs/picture_blend.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_wordmark.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// The cover of the slide's title behind the onboarding, with the app's name at
/// its top, fading into the page at its foot; plain while there is none.
class OnboardingPicture extends StatelessWidget {
  const OnboardingPicture({
    super.key,
    required this.media,
    required this.shade,
  });

  final Media? media;

  /// Opacity of the shade behind the name; the rest keeps its own light.
  final double shade;

  /// Room the name takes below the status bar.
  static const double nameHeight = 64;

  /// [media]'s cover decoded for the whole width of the screen.
  static ImageProvider? imageOf(BuildContext context, Media? media) {
    final url = media?.bestCover;
    if (url == null) return null;
    final width =
        MediaQuery.sizeOf(context).width *
        MediaQuery.devicePixelRatioOf(context);
    return ResizeImage(CachedNetworkImageProvider(url), width: width.ceil());
  }

  @override
  Widget build(BuildContext context) {
    final image = imageOf(context, media);
    return Stack(
      fit: StackFit.expand,
      children: [
        PictureBlend(
          id: media?.bestCover,
          image: image,
          child: image == null
              ? const ColoredBox(color: AppTheme.surfaceElevated)
              : Image(
                  image: image,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorBuilder: (_, _, _) =>
                      const ColoredBox(color: AppTheme.surfaceElevated),
                ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.54, 0.985],
              colors: [
                AppTheme.amoledBlack.withValues(alpha: 0),
                AppTheme.amoledBlack,
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: MediaQuery.paddingOf(context).top + 10,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -76,
                bottom: -76,
                left: 0,
                right: 0,
                child: _Shade(opacity: shade),
              ),
              const OnboardingWordmark(),
            ],
          ),
        ),
      ],
    );
  }
}

/// A soft dark spot that follows the picture's change.
class _Shade extends StatelessWidget {
  const _Shade({required this.opacity});

  final double opacity;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: opacity),
    duration: AppMotion.of(context, AppMotion.picture),
    builder: (context, value, _) => DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          transform: const _Stretched(),
          stops: const [0, 0.35, 0.7, 1],
          colors: [
            for (final part in const [1.0, 0.8, 0.3, 0.0])
              AppTheme.amoledBlack.withValues(alpha: value * part),
          ],
        ),
      ),
    ),
  );
}

/// Makes a round gradient as wide as its box.
class _Stretched extends GradientTransform {
  const _Stretched();

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final center = bounds.center;
    return Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..scaleByDouble(
        bounds.width / bounds.shortestSide,
        bounds.height / bounds.shortestSide,
        1,
        1,
      )
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
  }
}
