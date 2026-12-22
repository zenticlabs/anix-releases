import 'package:flutter/material.dart';

export 'package:anix/core/theme/app_accent_preset.dart';

/// Parses AniList's cover colors and adapts them to dark surfaces.
class DynamicColorUtils {
  DynamicColorUtils._();

  /// Parses `#RRGGBB` (or `#AARRGGBB`, the `#` optional); null when invalid.
  static Color? parseHex(String? hex) {
    if (hex == null || hex.trim().isEmpty) return null;
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length != 6 && cleaned.length != 8) return null;
    final normalized = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
    final value = int.tryParse(normalized, radix: 16);
    if (value == null) return null;
    return Color(value);
  }

  /// Clamps [source]'s lightness and saturation so it reads on dark surfaces;
  /// [fallback] when it is nearly grey, black or white.
  static Color vibrantOnDark(
    Color source, {
    Color fallback = const Color(0xFF3DB4F2),
  }) {
    final hsl = HSLColor.fromColor(source);
    if (hsl.saturation < 0.12 || hsl.lightness < 0.10 || hsl.lightness > 0.92) {
      return fallback;
    }
    final adjustedLightness = hsl.lightness.clamp(0.52, 0.72);
    final adjustedSaturation = hsl.saturation.clamp(0.40, 0.85);
    return hsl
        .withLightness(adjustedLightness)
        .withSaturation(adjustedSaturation)
        .toColor();
  }

  /// The dark card surface with a 6% tint of [accent].
  static Color tintedSurface(Color accent) {
    return Color.alphaBlend(
      accent.withValues(alpha: 0.06),
      const Color(0xFF101012),
    );
  }

  /// Picks high-contrast foreground (black or white) on top of [background].
  ///
  /// The cut-off favours white text on saturated mid-tones such as the AniList
  /// blue (luminance 0.40), where it reads well and keeps buttons vivid, while
  /// switching to black on the amber preset (#F59E0B, 0.44), where white text
  /// looks washed out.
  static Color contrastText(Color background) {
    return background.computeLuminance() > 0.42 ? Colors.black : Colors.white;
  }
}
