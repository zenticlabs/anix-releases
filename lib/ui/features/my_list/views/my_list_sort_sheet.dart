import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sort_option_row.dart';
import 'package:anix/ui/core/widgets/sort_sheet_frame.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Picks My List's order, styled like the list picker: a row per order,
/// the chosen one tinted with its direction on it. Another order applies
/// and closes; the chosen one again flips the direction.
Future<void> showListSortSheet({
  required BuildContext context,
  required MyListViewModel viewModel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => _ListSortSheet(viewModel: viewModel),
    ),
  );
}

class _ListSortSheet extends StatelessWidget {
  const _ListSortSheet({required this.viewModel});

  final MyListViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final l10n = context.l10n;
    final status = vm.selectedStatus;
    final listName =
        vm.customList ??
        (status == null ? l10n.all : status.labelFor(l10n, vm.selectedType));

    void pick(ListSortOption option) {
      HapticFeedback.selectionClick();
      final again = option == vm.sortOption;
      vm.setSortOption(option);
      if (!again) Navigator.of(context).pop();
    }

    return SortSheetFrame(
      title: l10n.sortBy,
      listName: listName,
      children: [
        for (final option in vm.sortOptions)
          SortOptionRow(
            option: option,
            selected: option == vm.sortOption,
            direction: option == vm.sortOption
                ? (
                    label: option.directionLabel(
                      l10n,
                      ascending: vm.sortAscending,
                    ),
                    ascending: vm.sortAscending,
                  )
                : null,
            onTap: () => pick(option),
          ),
        const Divider(height: 17),
        Text(
          l10n.sortFlipHint,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
        ),
      ],
    );
  }
}
