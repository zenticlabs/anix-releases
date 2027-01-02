import 'package:flutter/widgets.dart';

/// Durations of the app's tab changes, so they feel like one gesture. Each
/// is zero when the system asks for reduced motion.
abstract final class AppMotion {
  /// One main tab melting over another: almost a cut, as it happens all the
  /// time.
  static const Duration tab = Duration(milliseconds: 60);

  /// One section of a page dissolving into another.
  static const Duration section = Duration(milliseconds: 180);

  /// The picture on top turning into another.
  static const Duration picture = Duration(milliseconds: 320);

  /// The bottom bar's pill running to another tab, whose name opens.
  static const Duration navBar = Duration(milliseconds: 180);

  /// Since the tap on a tab, when all has been at rest for some frames: what
  /// its page has to do waits until then, not to take the movement's frames.
  static const Duration tabAtRest = Duration(milliseconds: 250);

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
