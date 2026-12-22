import 'dart:ui' as ui;

import 'package:anix/ui/core/widgets/baked_image.dart';
import 'package:flutter/material.dart';

/// A picture heavily blurred into a wash of its colors, behind a header.
/// Fills its parent.
class BlurredCover extends StatelessWidget {
  const BlurredCover({super.key, required this.imageUrl, this.opacity = 0.9});

  final String imageUrl;
  final double opacity;

  /// Width the picture is decoded and blurred at; the result is upscaled.
  static const int _bakeWidth = 96;

  /// Blur radius in [_bakeWidth]-sized pixels (about 26 logical px on screen).
  static const double _bakeSigma = 6;

  Future<ui.Image> _blur(ui.Image source) => BakedImage.draw(
    source.width,
    source.height,
    (canvas) => canvas.drawImage(
      source,
      Offset.zero,
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, opacity)
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: _bakeSigma,
          sigmaY: _bakeSigma,
          tileMode: TileMode.mirror,
        ),
    ),
  );

  @override
  Widget build(BuildContext context) => BakedImage(
    url: imageUrl,
    decodeWidth: _bakeWidth,
    bake: _blur,
    fadeIn: const Duration(milliseconds: 400),
  );
}
