import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/look_tile.dart';
import 'package:flutter/material.dart';

/// How scores are drawn, each style as a high and a middling one.
class ScoreStyleSelector extends StatelessWidget {
  const ScoreStyleSelector({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final AppScoreStyle selected;
  final ValueChanged<AppScoreStyle> onSelect;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final style in AppScoreStyle.values)
          Expanded(
            child: LookTile(
              label: style.label(context.l10n),
              isSelected: style == selected,
              onTap: () => onSelect(style),
              drawing: _Drawing(style: style),
            ),
          ),
      ],
    ),
  );
}

/// A high score over a middling one.
class _Drawing extends StatelessWidget {
  const _Drawing({required this.style});

  final AppScoreStyle style;

  @override
  Widget build(BuildContext context) => Container(
    height: 84,
    width: double.infinity,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: AppTheme.amoledBlack,
      borderRadius: BorderRadius.circular(8),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          for (final score in [92, 58])
            AppScoreBadge(
              score100: score.toDouble(),
              displayText: ScoreScale.text(score),
              styleOverride: style,
              fontSize: 16,
            ),
        ],
      ),
    ),
  );
}
