import 'package:anix/core/theme/app_score_style.dart';
import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:flutter/material.dart';

export 'package:anix/core/theme/app_score_style.dart';

/// Where a badge sits, which sets its size and fill.
enum AppScoreContext { card, cover, table }

/// The score style every badge follows, set from [AuthSession.scoreStyle].
class ScoreStyleController {
  ScoreStyleController._();

  static final ValueNotifier<AppScoreStyle> notifier =
      ValueNotifier<AppScoreStyle>(AppScoreStyle.minimal);

  static AppScoreStyle get current => notifier.value;

  static void set(AppScoreStyle style) {
    if (notifier.value != style) {
      notifier.value = style;
    }
  }
}

class AppScoreBadge extends StatelessWidget {
  const AppScoreBadge({
    super.key,
    required this.score100,
    required this.displayText,
    this.contextType = AppScoreContext.card,
    this.slashDenominator,
    this.fontSize,
    this.styleOverride,
    this.emphasizeMinimal = false,
    this.suffixColor = AppTheme.textMuted,
  });

  final double score100;
  final String displayText;
  final AppScoreContext contextType;
  final String? slashDenominator;
  final double? fontSize;
  final AppScoreStyle? styleOverride;
  final bool emphasizeMinimal;

  /// Of the "/10", outside of cover badges.
  final Color suffixColor;

  static double inferScore100(double rawScore, {String? scoreFormat}) {
    if (rawScore <= 0) return 0;
    if (scoreFormat != null) {
      return DuoComparison.normalizeScore(rawScore, scoreFormat);
    }
    return rawScore <= 10
        ? (rawScore * 10).clamp(0.0, 100.0)
        : rawScore.clamp(0.0, 100.0);
  }

  static String denominatorForFormat(String? scoreFormat, {double? rawScore}) {
    return switch (scoreFormat) {
      'POINT_100' => '/100',
      'POINT_5' => '/5',
      'POINT_3' => '/3',
      _ => (rawScore != null && rawScore > 10) ? '/100' : '/10',
    };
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

  static ({String label, Color color}) tierFor(double score100) {
    if (score100 >= 90) {
      return (label: 'S', color: const Color(0xFFC084FC));
    }
    if (score100 >= 80) {
      return (label: 'A', color: const Color(0xFF4ADE80));
    }
    if (score100 >= 70) {
      return (label: 'B', color: const Color(0xFF38BDF8));
    }
    if (score100 >= 55) {
      return (label: 'C', color: const Color(0xFFF5A623));
    }
    return (label: 'D', color: const Color(0xFFF87171));
  }

  double get _resolvedFontSize =>
      fontSize ??
      switch (contextType) {
        AppScoreContext.cover => 11.0,
        AppScoreContext.table => 10.5,
        AppScoreContext.card => 11.5,
      };

  @override
  Widget build(BuildContext context) {
    if (styleOverride != null) {
      return _buildForStyle(styleOverride!);
    }
    return ValueListenableBuilder<AppScoreStyle>(
      valueListenable: ScoreStyleController.notifier,
      builder: (_, style, _) => _buildForStyle(style),
    );
  }

  Widget _buildForStyle(AppScoreStyle style) {
    final fs = _resolvedFontSize;
    final semantic = semanticColor(score100);
    final isCover = contextType == AppScoreContext.cover;
    final isCard = contextType == AppScoreContext.card;
    final coverBorder = Colors.white.withValues(alpha: 0.16);
    final coverFill = Colors.black.withValues(alpha: 0.84);

    return switch (style) {
      AppScoreStyle.minimal => _buildMinimal(
        fs,
        semantic,
        isCover: isCover,
        coverFill: coverFill,
        coverBorder: coverBorder,
      ),
      AppScoreStyle.compact => _buildStarBadge(
        starColor: semantic,
        textColor: semantic,
        fontSize: fs,
        boxed: isCard || isCover,
        boxFill: isCover ? coverFill : Colors.white.withValues(alpha: 0.04),
        boxBorder: isCover ? coverBorder : Colors.white.withValues(alpha: 0.08),
        pillRadius: isCover ? 999 : 5,
        horizontalPad: isCard ? 6 : null,
        verticalPad: isCard ? 1.5 : null,
      ),
      AppScoreStyle.fraction => _buildFraction(
        fs,
        semantic,
        isCover: isCover,
        isCard: isCard,
        coverFill: coverFill,
        coverBorder: coverBorder,
      ),
      AppScoreStyle.rank => _buildRankSplit(
        fs,
        isCover: isCover,
        coverBorder: coverBorder,
      ),
    };
  }

  Widget _buildStarBadge({
    required Color starColor,
    required Color textColor,
    required double fontSize,
    required bool boxed,
    required Color boxFill,
    required Color boxBorder,
    required double pillRadius,
    double? horizontalPad,
    double? verticalPad,
  }) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(AppIcons.star, size: fontSize + 1.5, color: starColor),
        const SizedBox(width: 2.5),
        Text(
          displayText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: textColor,
            fontFeatures: AppTheme.tabularFigures,
            height: 1.1,
          ),
        ),
      ],
    );

    if (!boxed) return row;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal:
            horizontalPad ?? (contextType == AppScoreContext.cover ? 6.5 : 7),
        vertical:
            verticalPad ?? (contextType == AppScoreContext.table ? 2.5 : 3),
      ),
      decoration: BoxDecoration(
        color: boxFill,
        borderRadius: BorderRadius.circular(pillRadius),
        border: Border.all(color: boxBorder),
      ),
      child: row,
    );
  }

  ({String mainPart, String suffixPart}) _splitEditorialParts() {
    if (slashDenominator != null && slashDenominator!.isNotEmpty) {
      return (
        mainPart: displayText.endsWith('%')
            ? displayText.substring(0, displayText.length - 1)
            : displayText,
        suffixPart: slashDenominator!,
      );
    }
    if (displayText.endsWith('%')) {
      return (
        mainPart: displayText.substring(0, displayText.length - 1),
        suffixPart: '%',
      );
    }
    final parsed = double.tryParse(displayText.replaceAll(',', '.'));
    return (
      mainPart: displayText,
      suffixPart: parsed == null ? '/10' : ScoreScale.denominator,
    );
  }

  Widget _editorialRichText(
    double mainFontSize,
    double suffixFontSize,
    Color mainColor, {
    required bool isCover,
  }) {
    final parts = _splitEditorialParts();
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: parts.mainPart,
            style: TextStyle(
              fontSize: mainFontSize,
              fontWeight: FontWeight.w800,
              color: mainColor,
              fontFeatures: AppTheme.tabularFigures,
              height: 1.05,
            ),
          ),
          TextSpan(
            text: parts.suffixPart,
            style: TextStyle(
              fontSize: suffixFontSize,
              fontWeight: FontWeight.w600,
              color: isCover
                  ? Colors.white.withValues(alpha: 0.58)
                  : suffixColor,
              fontFeatures: AppTheme.tabularFigures,
              height: 1.05,
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildFraction(
    double fs,
    Color semantic, {
    required bool isCover,
    required bool isCard,
    required Color coverFill,
    required Color coverBorder,
  }) {
    final rich = _editorialRichText(
      fs + 0.5,
      fs * 0.78,
      semantic,
      isCover: isCover,
    );
    if (!isCover && !isCard) return rich;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCover ? 6.5 : 7.5,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: isCover ? coverFill : const Color(0xFF17171A),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isCover ? coverBorder : const Color(0xFF2B2B33),
        ),
      ),
      child: rich,
    );
  }

  Widget _buildMinimal(
    double fs,
    Color semantic, {
    required bool isCover,
    required Color coverFill,
    required Color coverBorder,
  }) {
    final mainSize = (!isCover && emphasizeMinimal) ? fs + 3.0 : fs + 0.5;
    final suffixSize = fs * 0.78;
    final rich = _editorialRichText(
      mainSize,
      suffixSize,
      semantic,
      isCover: isCover,
    );
    if (!isCover) return rich;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 3),
      decoration: BoxDecoration(
        color: coverFill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: coverBorder),
      ),
      child: rich,
    );
  }

  Widget _buildRankSplit(
    double fs, {
    required bool isCover,
    required Color coverBorder,
  }) {
    final tier = tierFor(score100);
    final vPad = contextType == AppScoreContext.table ? 2.5 : 3.0;
    final borderRadius = BorderRadius.circular(7);

    // The border is drawn over the clipped blocks, which would cover it.
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161619),
        borderRadius: borderRadius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: borderRadius,
        border: Border.all(
          color: isCover ? coverBorder : const Color(0xFF2D2D35),
        ),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: tier.color,
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: vPad),
                alignment: Alignment.center,
                child: Text(
                  tier.label,
                  style: TextStyle(
                    fontSize: fs - 0.5,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF09090B),
                    height: 1.05,
                  ),
                ),
              ),
              Container(
                color: const Color(0xFF161619),
                padding: EdgeInsets.symmetric(horizontal: 7, vertical: vPad),
                alignment: Alignment.center,
                child: Text(
                  displayText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fs,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontFeatures: AppTheme.tabularFigures,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
