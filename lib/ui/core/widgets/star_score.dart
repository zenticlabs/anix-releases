import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:flutter/material.dart';

/// A 0–100 score, as AniList's averages are, in the viewer's system and in
/// the style picked for scores: "★ 8.4" unless another was.
class StarScore extends StatelessWidget {
  const StarScore(this.score100, {super.key, this.fontSize = 12});

  final int score100;
  final double fontSize;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: ScoreScale.notifier,
    builder: (_, _, _) => AppScoreBadge(
      score100: score100.toDouble(),
      displayText: AppScoreBadge.communityText(score100),
      fontSize: fontSize,
    ),
  );
}
