import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_number_input_dialog.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_stepper_field.dart';
import 'package:flutter/material.dart';

/// Score stepper for the entry editor, shaped by the user's AniList score
/// format: stars (POINT_5), smileys (POINT_3) or a number. Tapping a number
/// lets the user type it.
class EntryScoreEditor extends StatelessWidget {
  const EntryScoreEditor({
    super.key,
    required this.scoreFormat,
    required this.score,
    required this.onChanged,
    this.label,
  });

  /// The field's label; "Score" when null (a category's name otherwise).
  final String? label;

  final String scoreFormat;
  final double score;
  final ValueChanged<double> onChanged;

  /// Highest score allowed by [format] (e.g. 100 for POINT_100).
  static double maxScoreFor(String format) => switch (format) {
    'POINT_100' => 100,
    'POINT_5' => 5,
    'POINT_3' => 3,
    _ => 10,
  };

  double get _maxScore => maxScoreFor(scoreFormat);

  bool get _isDecimal => scoreFormat == 'POINT_10_DECIMAL';

  bool get _isSymbolic => scoreFormat == 'POINT_5' || scoreFormat == 'POINT_3';

  double get _step => switch (scoreFormat) {
    'POINT_100' => 5,
    'POINT_10_DECIMAL' => 0.5,
    _ => 1,
  };

  void _nudge(double delta) {
    final next = ((score + delta) * 10).round() / 10;
    onChanged(next.clamp(0.0, _maxScore));
  }

  Future<void> _type(BuildContext context) async {
    final result = await showDialog<num>(
      context: context,
      builder: (_) => EntryNumberInputDialog(
        title: label ?? context.l10n.score,
        initialValue: score,
        max: _maxScore,
        decimal: _isDecimal,
      ),
    );
    if (result != null) onChanged(result.toDouble().clamp(0.0, _maxScore));
  }

  Widget _value(BuildContext context) {
    if (score == 0) {
      return Text(
        context.l10n.noScore,
        style: const TextStyle(color: AppTheme.textMuted),
      );
    }
    if (scoreFormat == 'POINT_3') {
      final icon = switch (score.round()) {
        1 => AppIcons.sad,
        2 => AppIcons.neutral,
        _ => AppIcons.happy,
      };
      return Icon(icon, size: 24, color: AppTheme.scoreAmber);
    }
    if (scoreFormat == 'POINT_5') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${score.round()}'),
          const SizedBox(width: 4),
          const Icon(AppIcons.star, size: 18, color: AppTheme.scoreAmber),
        ],
      );
    }
    return Text(
      _isDecimal ? score.toStringAsFixed(1) : '${score.round()}',
      style: TextStyle(
        color: AppScoreBadge.semanticColor(
          AppScoreBadge.inferScore100(score, scoreFormat: scoreFormat),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return EntryStepperField(
      label: label ?? context.l10n.score,
      value: _value(context),
      onDecrement: score > 0 ? () => _nudge(-_step) : null,
      onIncrement: score < _maxScore ? () => _nudge(_step) : null,
      onTapValue: _isSymbolic ? null : () => _type(context),
    );
  }
}
