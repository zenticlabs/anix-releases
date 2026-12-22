import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_switch_tile.dart';
import 'package:anix/ui/core/widgets/expandable_section.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_date_field.dart';
import 'package:flutter/material.dart';

/// Start/finish dates and the private switch, folded under "More options"
/// (collapsed; the row counts the ones that are set).
class EntryMoreOptions extends StatelessWidget {
  const EntryMoreOptions({
    super.key,
    required this.startedAt,
    required this.completedAt,
    required this.isPrivate,
    required this.onStartedAtChanged,
    required this.onCompletedAtChanged,
    required this.onPrivateChanged,
  });

  final FuzzyDate startedAt;
  final FuzzyDate completedAt;
  final bool isPrivate;
  final ValueChanged<FuzzyDate> onStartedAtChanged;
  final ValueChanged<FuzzyDate> onCompletedAtChanged;
  final ValueChanged<bool> onPrivateChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ExpandableSection(
      title: l10n.moreOptions,
      activeCount: [
        !startedAt.isEmpty,
        !completedAt.isEmpty,
        isPrivate,
      ].where((on) => on).length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledFieldRow(
            left: EntryDateField(
              label: l10n.startDate,
              date: startedAt,
              onChanged: onStartedAtChanged,
            ),
            right: EntryDateField(
              label: l10n.endDate,
              date: completedAt,
              onChanged: onCompletedAtChanged,
            ),
          ),
          const SizedBox(height: 6),
          AppSwitchTile(
            title: l10n.privateEntry,
            value: isPrivate,
            onChanged: onPrivateChanged,
            padding: const EdgeInsets.only(left: 4),
            titleStyle: const TextStyle(
              fontSize: 14,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
