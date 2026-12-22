import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_score_editor.dart';
import 'package:flutter/material.dart';

/// The entry editor's advanced scoring: one score stepper per category, two
/// to a row, in the user's score format.
class EntryAdvancedScores extends StatelessWidget {
  const EntryAdvancedScores({
    super.key,
    required this.categories,
    required this.scores,
    required this.scoreFormat,
    required this.onChanged,
  });

  final List<String> categories;
  final Map<String, double> scores;
  final String scoreFormat;

  /// A category's new score.
  final void Function(String category, double score) onChanged;

  @override
  Widget build(BuildContext context) {
    Widget field(String category) => EntryScoreEditor(
      label: category,
      scoreFormat: scoreFormat,
      score: scores[category] ?? 0,
      onChanged: (v) => onChanged(category, v),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            context.l10n.scoreByCategory,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppTheme.textMuted,
            ),
          ),
        ),
        for (var i = 0; i < categories.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 12),
          LabeledFieldRow(
            left: field(categories[i]),
            right: i + 1 < categories.length ? field(categories[i + 1]) : null,
          ),
        ],
      ],
    );
  }
}
