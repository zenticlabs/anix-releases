import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:flutter/material.dart';

/// How many titles came, counted up as they arrive.
class WelcomeTitleCount extends StatelessWidget {
  const WelcomeTitleCount(this.count, {super.key, required this.style});

  final int count;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final text = context.l10n.welcomeList(count);
    final parts = text.split('$count');
    if (parts.length != 2) return Text(text, style: style);
    final isStill = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: count.toDouble()),
      duration: isStill ? Duration.zero : const Duration(milliseconds: 1100),
      // It starts with the card, which comes after the covers.
      curve: const Interval(0.35, 1, curve: Curves.easeOutQuad),
      builder: (context, shown, _) => Text.rich(
        TextSpan(
          children: [
            TextSpan(text: parts.first),
            TextSpan(
              text: '${shown.round()}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: HorizonColors.text,
              ),
            ),
            TextSpan(text: parts.last),
          ],
        ),
        style: style,
      ),
    );
  }
}
