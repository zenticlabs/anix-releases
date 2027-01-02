import 'dart:math' as math;

import 'package:anix/ui/core/widgets/delayed_entrance.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/welcome/view_models/welcome_view_model.dart';
import 'package:flutter/material.dart';

/// Suri on the upper edge of the card, coming up from behind it at each step.
class WelcomeSuri extends StatelessWidget {
  const WelcomeSuri({super.key, required this.step, required this.delay});

  final WelcomeStep step;
  final Duration delay;

  static double sizeOf(WelcomeStep step) => switch (step) {
    WelcomeStep.list => 112,
    WelcomeStep.greeting => 138,
    WelcomeStep.navBar => 141,
    WelcomeStep.alerts => 140,
  };

  /// How much of her is over the card: the hands that hold on to it.
  static double overlapOf(WelcomeStep step) =>
      step == WelcomeStep.list ? 11 : 0;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: DelayedEntrance(
      delay: delay,
      duration: const Duration(milliseconds: 450),
      builder: (context, t, child) => FractionalTranslation(
        // Never off the edge she stands on.
        translation: Offset(0, math.max(0, 1.1 * (1 - t))),
        child: child,
      ),
      child: SuriIllustration(
        size: sizeOf(step),
        pose: switch (step) {
          WelcomeStep.list => SuriPose.peeking,
          WelcomeStep.greeting => SuriPose.suggesting,
          WelcomeStep.navBar => SuriPose.placingNavBar,
          WelcomeStep.alerts => SuriPose.newEpisode,
        },
      ),
    ),
  );
}
