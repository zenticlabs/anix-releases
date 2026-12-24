import 'package:flutter/widgets.dart';

/// Durations of the app's tab changes, so they feel like one gesture. Each
/// is zero when the system asks for reduced motion.
abstract final class AppMotion {
  /// One section of a page dissolving into another.
  static const Duration section = Duration(milliseconds: 180);

  /// The picture on top turning into another.
  static const Duration picture = Duration(milliseconds: 320);

  /// A main tab blending into another: barely slower than a cut.
  static const Duration tab = Duration(milliseconds: 100);

  /// A pill changing color.
  static const Duration pill = Duration(milliseconds: 150);

  /// An underline sliding to another tab.
  static const Duration slide = Duration(milliseconds: 220);

  /// A progress ring filling up, and its number changing, after a +1.
  static const Duration progress = Duration(milliseconds: 350);

  /// The cover's hop when its title is finished.
  static const Duration finish = Duration(milliseconds: 420);

  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
