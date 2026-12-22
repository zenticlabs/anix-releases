import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/baked_image.dart';
import 'package:flutter/material.dart';

/// One sharp picture filling its box from the screen's top edge: dark under
/// the title and the search, clearer in the middle, page color at the bottom.
/// Its colors are muted and a bright one is brought down, so no title shouts
/// louder than another. A new [url] fades over the old one.
class TopPicture extends StatelessWidget {
  const TopPicture({
    super.key,
    required this.url,
    this.quiet = false,
    this.lift = false,
    this.alignment = Alignment.center,
  });

  final String? url;

  /// Keeps the whole picture dim, when no highlight shows it off.
  final bool quiet;

  /// Brings a dark picture up too, so that it doesn't vanish when quiet.
  final bool lift;

  /// What stays in sight of a picture taller or wider than the box.
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final picture = url;
    final still = MediaQuery.disableAnimationsOf(context);
    Color shade(double alpha) => AppTheme.amoledBlack.withValues(alpha: alpha);
    return Stack(
      fit: StackFit.expand,
      children: [
        // Ends a little above the shade, whose last row may be see-through.
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: AnimatedSwitcher(
            duration: still ? Duration.zero : const Duration(milliseconds: 320),
            layoutBuilder: (current, previous) =>
                Stack(fit: StackFit.expand, children: [...previous, ?current]),
            child: picture == null
                ? const SizedBox.shrink()
                : BakedImage(
                    key: ValueKey(picture),
                    url: picture,
                    // A wide banner shows a narrow slice: it needs its full
                    // 1900 px. Covers are smaller and are never scaled up.
                    decodeWidth: 1900,
                    bake: (source) =>
                        _PictureTone.apply(picture, source, lift: lift),
                    fadeIn: const Duration(milliseconds: 240),
                    alignment: alignment,
                  ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: quiet
                  ? const [0, 0.4, 0.75, 0.985]
                  : const [0, 0.33, 0.47, 0.6, 0.84, 0.985],
              colors: quiet
                  ? [
                      shade(0.55),
                      shade(0.55),
                      shade(0.82),
                      AppTheme.amoledBlack,
                    ]
                  : [
                      shade(0.6),
                      shade(0.54),
                      shade(0.26),
                      shade(0.66),
                      shade(0.9),
                      AppTheme.amoledBlack,
                    ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Mutes a picture by how bright it is.
abstract final class _PictureTone {
  /// Average brightness (0–1) a picture may keep.
  static const double _maxBrightness = 0.3;
  static const double _saturation = 0.6;

  /// How much a dark picture may be brought up.
  static const double _maxLift = 2.2;

  /// When the brightness can't be read.
  static const double _fallbackGain = 0.65;

  static const _luma = [0.2126, 0.7152, 0.0722];

  /// The gain measured for each picture, by its URL.
  static final Map<String, double> _gains = {};

  static Future<ui.Image> apply(
    String url,
    ui.Image source, {
    required bool lift,
  }) async {
    final measured = _gains[url] ??= await _measure(source);
    final gain = lift ? measured : math.min(measured, 1.0);
    return BakedImage.draw(
      source.width,
      source.height,
      (canvas) => canvas.drawImage(
        source,
        Offset.zero,
        Paint()..colorFilter = _filter(gain),
      ),
    );
  }

  static ColorFilter _filter(double gain) => ColorFilter.matrix([
    for (var channel = 0; channel < 3; channel++) ...[
      for (final (i, weight) in _luma.indexed)
        gain * ((1 - _saturation) * weight + (i == channel ? _saturation : 0)),
      0,
      0,
    ],
    ...const [0, 0, 0, 1, 0],
  ]);

  /// The gain for [source], read from a tiny copy of it.
  static Future<double> _measure(ui.Image source) async {
    const width = 48;
    final height = math.max(1, (width * source.height / source.width).round());
    final copy = await BakedImage.draw(
      width,
      height,
      (canvas) => paintImage(
        canvas: canvas,
        rect: Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        image: source,
        fit: BoxFit.fill,
      ),
    );
    final bytes = await copy.toByteData();
    copy.dispose();
    if (bytes == null) return _fallbackGain;
    // Only the middle of a wide banner is on screen.
    var sum = 0.0;
    var count = 0;
    for (var i = 0; i + 3 < bytes.lengthInBytes; i += 4) {
      final x = (i ~/ 4) % width;
      if (x < width ~/ 3 || x > width * 2 ~/ 3) continue;
      for (final (channel, weight) in _luma.indexed) {
        sum += weight * bytes.getUint8(i + channel);
      }
      count++;
    }
    final brightness = count == 0 ? 1.0 : sum / count / 255;
    return (_maxBrightness / math.max(brightness, 0.01)).clamp(0.35, _maxLift);
  }
}
