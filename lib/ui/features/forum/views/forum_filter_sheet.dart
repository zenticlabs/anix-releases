import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:anix/ui/core/widgets/filter_sheet_scaffold.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:flutter/material.dart';

/// The order of the forum's list and whether only what is followed shows (the
/// category has its tabs); completes with whether they were applied.
/// [canFollow]: only who is signed in follows threads.
Future<bool> showForumFilterSheet(
  BuildContext context,
  ForumHomeViewModel viewModel, {
  required bool canFollow,
}) async {
  var sort = viewModel.sort;
  var onlyFollowed = viewModel.onlyFollowed;
  final applied = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setSheetState) {
        final l10n = context.l10n;
        return FilterSheetScaffold(
          title: l10n.filters,
          applyLabel: l10n.applyFilters,
          onClear: !onlyFollowed
              ? null
              : () => setSheetState(() => onlyFollowed = false),
          onApply: () {
            Navigator.of(context).pop(true);
            viewModel.show(
              sort: sort,
              category: viewModel.category,
              onlyFollowed: onlyFollowed,
            );
          },
          children: [
            LabeledFieldRow(
              left: ChoiceField<ForumThreadSort>(
                label: l10n.threadOrder,
                value: sort,
                options: [
                  for (final option in ForumThreadSort.values)
                    (value: option, label: option.label(l10n)),
                ],
                onChanged: (value) => setSheetState(() => sort = value),
              ),
              right: !canFollow
                  ? null
                  : ChoiceField<bool>(
                      label: l10n.discussions,
                      value: onlyFollowed,
                      options: [
                        (value: false, label: l10n.forumCategoryAll),
                        (value: true, label: l10n.following),
                      ],
                      onChanged: (value) =>
                          setSheetState(() => onlyFollowed = value),
                    ),
            ),
          ],
        );
      },
    ),
  );
  return applied ?? false;
}
