import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:anix/ui/core/widgets/filter_sheet_scaffold.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:flutter/material.dart';

/// The order and the category of the forum's list.
Future<void> showForumFilterSheet(
  BuildContext context,
  ForumHomeViewModel viewModel,
) async {
  var sort = viewModel.sort;
  // A null value would read as "nothing picked".
  var category = (viewModel.category,);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setSheetState) {
        final l10n = context.l10n;
        return FilterSheetScaffold(
          title: l10n.filters,
          applyLabel: l10n.applyFilters,
          onClear: category.$1 == null
              ? null
              : () => setSheetState(() => category = (null,)),
          onApply: () {
            Navigator.of(context).pop();
            viewModel.show(sort: sort, category: category.$1);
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
              right: ChoiceField<(ForumCategory?,)>(
                label: l10n.forumCategory,
                value: category,
                options: [
                  (value: (null,), label: l10n.forumCategoryAll),
                  for (final option in ForumCategory.values)
                    (value: (option,), label: option.label(l10n)),
                ],
                onChanged: (value) => setSheetState(() => category = value),
              ),
            ),
          ],
        );
      },
    ),
  );
}
