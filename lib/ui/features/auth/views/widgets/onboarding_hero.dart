import 'dart:math' as math;

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/cover_wall.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_feature_cards.dart';
import 'package:flutter/material.dart';

/// Top of the onboarding screen: trending covers wall, Suri waving and the
/// floating feature cards.
class OnboardingHero extends StatelessWidget {
  const OnboardingHero({super.key, required this.coverUrls});

  final List<String> coverUrls;

  static const suriAsset = 'assets/images/suri_wave.png';

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        // The room left for Suri under the cards.
        final usable = height - topInset - 200;
        final suriWidth = math
            .min(math.min(318.0, width * 0.82), usable * 870 / 900)
            .clamp(160.0, 318.0);
        final showSecondaryCards = height - topInset >= 400;

        return ClipRect(
          child: Semantics(
            label: context.l10n.onboardingMascotLabel,
            image: true,
            child: ExcludeSemantics(
              child: Stack(
                children: [
                  Positioned.fill(child: CoverWall(urls: coverUrls)),
                  const Positioned.fill(child: _WallShade()),
                  Positioned(
                    bottom: -2,
                    left: width / 2 - suriWidth * 0.46,
                    width: suriWidth,
                    child: Image.asset(suriAsset, fit: BoxFit.contain),
                  ),
                  Positioned.fill(
                    child: OnboardingFeatureCards(
                      topInset: topInset,
                      showSecondaryCards: showSecondaryCards,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WallShade extends StatelessWidget {
  const _WallShade();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x990A0A0B), Color(0x660A0A0B), Color(0xF20A0A0B)],
              stops: [0, 0.35, 1],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, 0.56),
              radius: 0.75,
              colors: [Color(0xD90A0A0B), Color(0x000A0A0B)],
            ),
          ),
        ),
      ],
    );
  }
}
