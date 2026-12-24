import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/cover_foot.dart';
import 'package:flutter/material.dart';

/// AniList's community score in the viewer's system, beside a star.
class StarScore extends StatelessWidget {
  const StarScore(this.score100, {super.key, this.fontSize = 12});

  final int score100;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(AppIcons.star, size: fontSize, color: AppTheme.scoreAmber),
      const SizedBox(width: 3),
      Text(
        AppScoreBadge.communityText(score100),
        style: CoverFoot.textStyle.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
