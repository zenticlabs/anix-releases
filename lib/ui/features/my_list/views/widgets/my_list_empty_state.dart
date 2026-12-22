import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';

/// A list with no titles, or none matching the search and filters, which
/// [onClearFilters] drops. Can be pulled to refresh.
class MyListEmptyState extends StatelessWidget {
  const MyListEmptyState({
    super.key,
    required this.viewModel,
    required this.statusLabel,
    required this.onClearFilters,
  });

  final MyListViewModel viewModel;
  final String statusLabel;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = viewModel;
    final isSearching = vm.filterQuery.isNotEmpty;
    final hasFilter = isSearching || vm.hasActiveFilters;
    return RefreshIndicator(
      onRefresh: () => vm.loadLists(forceRefresh: true),
      child: ListView(
        children: [
          const SizedBox(height: 90),
          ErrorEmptyState(
            pose: isSearching
                ? SuriPose.searchNoResults
                : hasFilter
                ? SuriPose.adjustingFilters
                : SuriPose.emptyList,
            title: l10n.nothingHere,
            message: isSearching
                ? l10n.nothingFoundFor(vm.filterQuery)
                : hasFilter
                ? l10n.noItemsMatchFilters
                : l10n.myListEmptyStatus(statusLabel),
            actionLabel: hasFilter ? l10n.clearFilters : null,
            onAction: hasFilter ? onClearFilters : null,
          ),
        ],
      ),
    );
  }
}
