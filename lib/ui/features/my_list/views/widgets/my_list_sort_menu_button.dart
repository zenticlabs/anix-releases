import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_sort_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The sort icon at the end of the search field: opens the order sheet.
class MyListSortMenuButton extends StatelessWidget {
  const MyListSortMenuButton({super.key, required this.viewModel});

  final MyListViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.sortBy,
      icon: const Icon(AppIcons.sort, size: 20, color: AppTheme.textSecondary),
      onPressed: () {
        HapticFeedback.selectionClick();
        showListSortSheet(context: context, viewModel: viewModel);
      },
    );
  }
}
