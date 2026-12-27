import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';

/// What a cover looks like at the middle of its top, where the opening screen
/// writes the app's name over it.
class CoverTop {
  const CoverTop({required this.detail, required this.light});

  /// How busy it is: 0 for a plain sky, above [calmDetail] for a crowd or
  /// the title printed on a manga.
  final double detail;

  /// Luminance of its brightest tenth, from 0 to 1.
  final double light;

  static const double calmDetail = 9;

  bool get isCalm => detail <= calmDetail;

  /// Opacity of the black that lets white text read over it (4:1), up to
  /// [_maxShade] so that the picture keeps its light.
  double get shade {
    const wanted = 1.05 / 4 - 0.05;
    if (light <= wanted) return 0;
    // Luminance goes about with the 2.2 power of what is on screen.
    final alpha = 1 - math.pow(wanted / light, 1 / 2.2);
    return math.min(_maxShade, alpha.toDouble());
  }

  static const double _maxShade = 0.3;

  /// Measures the cover at [url] on its smallest version; null if it can't
  /// be loaded.
  static Future<CoverTop?> read(String url) async {
    final small = url.replaceFirst('/cover/large/', '/cover/small/');
    ui.Image? image;
    try {
      image = await _load(
        ResizeImage(CachedNetworkImageProvider(small), width: 100),
      );
      final bytes = await image.toByteData();
      return bytes == null ? null : measure(bytes, image.width, image.height);
    } catch (_) {
      return null;
    } finally {
      image?.dispose();
    }
  }

  static Future<ui.Image> _load(ImageProvider provider) {
    final loaded = Completer<ui.Image>();
    final stream = provider.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        loaded.isCompleted ? info.dispose() : loaded.complete(info.image);
        stream.removeListener(listener);
      },
      onError: (error, stack) {
        if (!loaded.isCompleted) loaded.completeError(error, stack);
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
    return loaded.future.timeout(const Duration(seconds: 6));
  }

  /// Measures an RGBA picture about 100 pixels wide.
  static CoverTop measure(ByteData rgba, int width, int height) {
    final left = (width * 0.37).round();
    final right = (width * 0.63).round();
    final top = math.min(height - 1, (width * 0.092).round());
    final bottom = math.min(height, (width * 0.236).round());
    final columns = right - left;
    final rows = bottom - top;

    final gray = Float64List(columns * rows);
    final light = Float64List(columns * rows);
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < columns; x++) {
        final at = ((top + y) * width + left + x) * 4;
        final r = rgba.getUint8(at);
        final g = rgba.getUint8(at + 1);
        final b = rgba.getUint8(at + 2);
        gray[y * columns + x] = 0.299 * r + 0.587 * g + 0.114 * b;
        light[y * columns + x] = Color.fromARGB(
          255,
          r,
          g,
          b,
        ).computeLuminance();
      }
    }

    // Detail is how far each point is from the average of those around it.
    var detail = 0.0;
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < columns; x++) {
        var sum = 0.0;
        for (var dy = -2; dy <= 2; dy++) {
          for (var dx = -2; dx <= 2; dx++) {
            final ny = (y + dy).clamp(0, rows - 1);
            final nx = (x + dx).clamp(0, columns - 1);
            sum += gray[ny * columns + nx];
          }
        }
        detail += (gray[y * columns + x] - sum / 25).abs();
      }
    }
    light.sort();
    return CoverTop(
      detail: detail / gray.length,
      light: light[(light.length * 0.9).floor()],
    );
  }
}
