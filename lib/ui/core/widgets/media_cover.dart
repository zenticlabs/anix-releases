import 'dart:math' as math;

import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/widgets/cover_hero.dart';
import 'package:anix/ui/core/widgets/section_blend.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class MediaCover extends StatelessWidget {
  const MediaCover({
    super.key,
    required this.imageUrl,
    this.coverColorHex,
    this.width,
    this.height,
    this.borderRadius = 14,
    this.decodeWidth,
    this.alignment = Alignment.center,
    this.hero = true,
    this.heroUrl,
  });

  /// Somebody's picture: a circle, which has no page to fly to.
  const MediaCover.avatar({
    super.key,
    required this.imageUrl,
    required double size,
  }) : coverColorHex = null,
       width = size,
       height = size,
       borderRadius = size / 2,
       decodeWidth = null,
       alignment = Alignment.center,
       hero = false,
       heroUrl = null;

  final String? imageUrl;
  final String? coverColorHex;
  final double? width;
  final double? height;
  final double borderRadius;

  /// Pixels to decode [imageUrl] at when [width] isn't given; null is enough
  /// for a cover on a card, at most about a third of the screen wide.
  final int? decodeWidth;

  /// What stays in sight of a picture taller or wider than the box.
  final Alignment alignment;

  /// Lets this cover fly to the detail screen when it opens ([CoverHero]).
  /// Off for the detail header itself, which is the flight's destination.
  final bool hero;

  /// The cover of the title when [imageUrl] is another picture of it (its
  /// banner), which turns into the cover as it flies.
  final String? heroUrl;

  static const double _aspectRatio = 0.7;

  /// Only the width: with both sides set the picture would be squeezed into
  /// the box's shape instead of cropped to it.
  int _decodeWidth(BuildContext context) {
    final box = width ?? double.infinity;
    if (!box.isFinite && decodeWidth != null) return decodeWidth!;
    final logical = box.isFinite
        ? math.max(box, (height ?? 0) * _aspectRatio)
        : MediaQuery.sizeOf(context).width * 0.36;
    return (logical * MediaQuery.devicePixelRatioOf(context)).ceil();
  }

  @override
  Widget build(BuildContext context) {
    final fallbackColor =
        DynamicColorUtils.parseHex(coverColorHex) ?? AppTheme.surfaceElevated;
    final image = SizedBox(
      width: width,
      height: height,
      child: imageUrl == null || imageUrl!.isEmpty
          ? Container(
              color: fallbackColor.withValues(alpha: 0.35),
              child: const Icon(AppIcons.movie, color: AppTheme.textSecondary),
            )
          : CachedNetworkImage(
              imageUrl: imageUrl!,
              fit: BoxFit.cover,
              alignment: alignment,
              memCacheWidth: _decodeWidth(context),
              fadeInDuration: SectionBlend.isBlending(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 120),
              fadeOutDuration: Duration.zero,
              placeholder: (context, url) => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      fallbackColor.withValues(alpha: 0.35),
                      AppTheme.surfaceBase,
                    ],
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: AppTheme.surfaceCard,
                child: const Icon(
                  AppIcons.brokenImage,
                  color: AppTheme.textMuted,
                ),
              ),
            ),
    );

    final Widget cover = borderRadius <= 0
        ? image
        : ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: image,
          );
    final url = heroUrl ?? imageUrl;
    if (!hero || url == null || url.isEmpty) return cover;
    return CoverHero(url: url, morphs: url != imageUrl, child: cover);
  }
}
