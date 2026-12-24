import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:flutter/material.dart';

/// A list's order and its direction, side by side in a filter sheet.
class ListSortFields extends StatelessWidget {
  const ListSortFields({
    super.key,
    required this.options,
    required this.option,
    required this.ascending,
    required this.onChanged,
    this.scoreLabel,
  });

  final List<ListSortOption> options;
  final ListSortOption option;
  final bool ascending;
  final void Function(ListSortOption option, bool ascending) onChanged;

  /// Whose score it is, in another person's list.
  final String? scoreLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LabeledFieldRow(
      left: ChoiceField<ListSortOption>(
        label: l10n.sortBy,
        value: option,
        options: [
          for (final opt in options)
            (
              value: opt,
              label: opt == ListSortOption.score
                  ? scoreLabel ?? opt.label(l10n)
                  : opt.label(l10n),
            ),
        ],
        onChanged: (opt) {
          if (opt != option) onChanged(opt, ListSorts.startsAscending(opt));
        },
      ),
      right: ChoiceField<bool>(
        label: l10n.sortOrder,
        value: ascending,
        leading: Icon(
          ascending ? AppIcons.arrowUp : AppIcons.arrowDown,
          size: 17,
          color: Theme.of(context).colorScheme.primary,
        ),
        options: [
          (value: false, label: l10n.descending),
          (value: true, label: l10n.ascending),
        ],
        onChanged: (asc) => onChanged(option, asc),
      ),
    );
  }
}
