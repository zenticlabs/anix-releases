import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/header_icon_button.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_sheets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The filters button (with its active dot) in My List's header; the layout is
/// chosen in the filters.
class MyListHeaderActions extends StatelessWidget {
  const MyListHeaderActions({super.key, required this.viewModel});

  final MyListViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return HeaderIconButton(
      icon: const Icon(AppIcons.filters),
      tooltip: context.l10n.filters,
      showDot: viewModel.hasActiveFilters,
      onPressed: () {
        HapticFeedback.selectionClick();
        showListFilterSheet(context: context, viewModel: viewModel);
      },
    );
  }
}
