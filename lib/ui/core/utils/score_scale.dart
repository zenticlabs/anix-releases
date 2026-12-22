import 'package:flutter/foundation.dart';

/// The signed-in user's AniList scoring system, which every score in the
/// app is written in: community averages, means and gaps (AniList's 0–100)
/// as well as the user's own scores. Synced by `AuthViewModel`.
abstract final class ScoreScale {
  static final ValueNotifier<String> notifier = ValueNotifier<String>(
    'POINT_10_DECIMAL',
  );

  static String get format => notifier.value;

  static void set(String format) {
    if (format.isNotEmpty && notifier.value != format) {
      notifier.value = format;
    }
  }

  /// The top of the scale: 100, 10, 5 or 3.
  static double get max => switch (format) {
    'POINT_100' => 100,
    'POINT_5' => 5,
    'POINT_3' => 3,
    _ => 10,
  };

  /// "/100", "/10", "/5" or "/3".
  static String get denominator => '/${max.round()}';

  /// [score100] (0–100) on the user's scale.
  static double fromHundred(num score100) => score100 * max / 100;

  /// An average or a gap on AniList's 0–100 scale, written in the user's
  /// system: 84 → "84", "8.4", "4.2" or "2.5".
  static String text(num score100) {
    final value = fromHundred(score100);
    return format == 'POINT_100'
        ? value.round().toString()
        : value.toStringAsFixed(1);
  }
}
