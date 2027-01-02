import 'package:anix/core/theme/app_score_style.dart';
import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/filled_star.dart';
import 'package:flutter/material.dart';

export 'package:anix/core/theme/app_score_style.dart';

/// The score style every badge follows, set from [AuthSession.scoreStyle].
class ScoreStyleController {
  ScoreStyleController._();

  static final ValueNotifier<AppScoreStyle> notifier =
      ValueNotifier<AppScoreStyle>(AppScoreStyle.minimal);

  static void set(AppScoreStyle style) {
    if (notifier.value != style) {
      notifier.value = style;
    }
  }
}

/// The only drawing of a score, in the style picked in the settings: minimal
/// is a star filled up to the score and the number, compact the number on a
/// seal of the score's color and rank a letter's seal beside the number. Flat, all of them: no borders.
class AppScoreBadge extends StatelessWidget {
  const AppScoreBadge({
    super.key,
    required this.score100,
    required this.displayText,
    this.fontSize = 14,
    this.styleOverride,
    this.showsStar = true,
  });

  final double score100;
  final String displayText;
  final double fontSize;
  final AppScoreStyle? styleOverride;

  /// Of the minimal style; off where rows of scores would repeat it.
  final bool showsStar;

  static double inferScore100(double rawScore, {String? scoreFormat}) {
    if (rawScore <= 0) return 0;
    if (scoreFormat != null) {
      return DuoComparison.normalizeScore(rawScore, scoreFormat);
    }
    return rawScore <= 10
        ? (rawScore * 10).clamp(0.0, 100.0)
        : rawScore.clamp(0.0, 100.0);
  }

  /// AniList's 0–100 community score in the user's system: 84 → "8.4".
  static String communityText(num score100) => ScoreScale.text(score100);

  /// Four tiers out of 10: 8+ great, 6.5+ good, 5+ fair, below 5 poor.
  static Color semanticColor(double score100) {
    if (score100 >= 80) return AppTheme.scoreGreat;
    if (score100 >= 65) return AppTheme.scoreGood;
    if (score100 >= 50) return AppTheme.scoreFair;
    if (score100 > 0) return AppTheme.scorePoor;
    return AppTheme.textMuted;
  }

  /// The calmer colors of [semanticColor]'s tiers, for a filled seal.
  static Color sealColor(double score100) {
    if (score100 >= 80) return AppTheme.sealGreen;
    if (score100 >= 65) return AppTheme.sealYellow;
    if (score100 >= 50) return AppTheme.sealOrange;
    return AppTheme.sealRed;
  }

  /// Gold for the best; the low ones stay grey instead of shouting.
  static ({String label, Color color}) tierFor(double score100) {
    if (score100 >= 90) return (label: 'S', color: AppTheme.sealGold);
    if (score100 >= 80) return (label: 'A', color: AppTheme.sealGreen);
    if (score100 >= 70) return (label: 'B', color: AppTheme.sealBlue);
    if (score100 >= 55) return (label: 'C', color: AppTheme.textSecondary);
    return (label: 'D', color: AppTheme.textMuted);
  }

  @override
  Widget build(BuildContext context) {
    // Seals and stars grow with the text beside them.
    final em = MediaQuery.textScalerOf(context).scale(fontSize);
    if (styleOverride case final style?) return _buildForStyle(style, em);
    return ValueListenableBuilder<AppScoreStyle>(
      valueListenable: ScoreStyleController.notifier,
      builder: (_, style, _) => _buildForStyle(style, em),
    );
  }

  Widget _buildForStyle(AppScoreStyle style, double em) => switch (style) {
    AppScoreStyle.minimal => _beside(
      em * 0.22,
      showsStar ? FilledStar(share: score100 / 100, size: em * 1.2) : null,
    ),
    AppScoreStyle.compact => DecoratedBox(
      decoration: BoxDecoration(
        color: sealColor(score100),
        borderRadius: BorderRadius.circular(em * 0.5),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: em * 0.5,
          vertical: em * 0.26,
        ),
        child: _text(displayText, AppTheme.amoledBlack),
      ),
    ),
    AppScoreStyle.rank => _beside(em * 0.5, _rankSeal(em)),
  };

  Widget _rankSeal(double em) {
    final tier = tierFor(score100);
    return Container(
      width: em * 1.62,
      height: em * 1.62,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tier.color,
        borderRadius: BorderRadius.circular(em * 0.46),
      ),
      child: _text(tier.label, AppTheme.amoledBlack),
    );
  }

  /// The number, after its star or its seal.
  Widget _beside(double gap, Widget? lead) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (lead != null) ...[lead, SizedBox(width: gap)],
      _text(displayText, AppTheme.textPrimary),
    ],
  );

  Widget _text(String text, Color color) => Text(
    text,
    maxLines: 1,
    style: TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      color: color,
      fontFeatures: AppTheme.tabularFigures,
      height: 1.1,
    ),
  );
}
