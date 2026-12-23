import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/menu_option_pill.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:anix/ui/features/duo/view_models/duo_view_model.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_exclusive_row.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_list_shared.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_search_controls_row.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';

/// The Duo "Exclusive" tab: the friend's titles missing from your list, each
/// with a quick save, as slivers.
class DuoExclusiveSection extends StatelessWidget {
  const DuoExclusiveSection({
    super.key,
    required this.shownAt,
    required this.viewModel,
    required this.comparison,
    required this.searchController,
    required this.myListViewModel,
    required this.addingPlanMediaIds,
    required this.onOpenMedia,
    required this.onQuickAdd,
  });

  final DuoViewModel viewModel;
  final DuoComparison comparison;
  final TextEditingController searchController;
  final MyListViewModel myListViewModel;
  final Set<int> addingPlanMediaIds;
  final ValueChanged<Media> onOpenMedia;
  final ValueChanged<Media> onQuickAdd;

  /// When this tab was shown, for the cards' staggered entrance.
  final DateTime shownAt;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final comp = comparison;
    final scheme = Theme.of(context).colorScheme;
    final items = vm.filteredExclusive;
    final ownerScoreFormat = comp.friend.scoreFormat;

    if (comp.onlyFriend.isEmpty) {
      return SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: ErrorEmptyState(
              pose: SuriPose.duoMatch,
              title: context.l10n.duoNoExclusiveTitle,
              message: context.l10n.duoNoExclusiveMessage,
            ),
          ),
        ],
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DuoSearchControlsRow(
                  controller: searchController,
                  hintText: context.l10n.duoSearchExclusiveHint(
                    comp.friend.name,
                  ),
                  onQueryChanged: vm.setExclusiveQuery,
                  hasActiveFilters: vm.exclusiveAttributes.isActive,
                  onTapFilter: () => showDuoAttributeFilterSheet(
                    context,
                    title: context.l10n.duoFilterExclusive,
                    mediaType: vm.selectedType,
                    availableFormats: vm.availableExclusiveFormats,
                    genreCounts: vm.exclusiveGenreCounts,
                    loadTagCounts: vm.loadExclusiveTagCounts,
                    initial: vm.exclusiveAttributes,
                    onApply: vm.setExclusiveAttributes,
                  ),
                ),
                if (vm.exclusiveAttributes.isActive) ...[
                  const SizedBox(height: 8),
                  buildDuoActiveFilters(
                    context,
                    mediaType: vm.selectedType,
                    filter: vm.exclusiveAttributes,
                    onChanged: vm.setExclusiveAttributes,
                  ),
                ],
                const SizedBox(height: 10),
                UnderlineTabs(
                  tabs: [
                    for (final filter in DuoExclusiveFilter.values)
                      UnderlineTab(filter.label(context.l10n)),
                  ],
                  selectedIndex: DuoExclusiveFilter.values.indexOf(
                    vm.exclusiveFilter,
                  ),
                  onSelect: (i) =>
                      vm.setExclusiveFilter(DuoExclusiveFilter.values[i]),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${context.l10n.titlesCount(items.length)} · ${context.l10n.duoHoldToSave}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildExclusiveSortButton(context, vm, scheme),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: ErrorEmptyState(
              pose: SuriPose.searchNoResults,
              title: context.l10n.nothingFound,
              message: context.l10n.nothingFoundHint,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.builder(
              itemCount: items.length,
              itemBuilder: duoStaggered(shownAt, (context, index) {
                final entry = items[index];
                return DuoExclusiveRow(
                  key: ValueKey('duo_ex_row_${entry.mediaId}'),
                  entry: entry,
                  scoreFormat: ownerScoreFormat,
                  isOnMyList: myListViewModel.findEntry(entry.mediaId) != null,
                  isAdding: addingPlanMediaIds.contains(entry.mediaId),
                  onTap: () => onOpenMedia(entry.media),
                  onSave: () => onQuickAdd(entry.media),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildExclusiveSortButton(
    BuildContext context,
    DuoViewModel vm,
    ColorScheme scheme,
  ) {
    return PopupMenuButton<DuoExclusiveSort>(
      onSelected: vm.setExclusiveSort,
      tooltip: context.l10n.sort,
      itemBuilder: (_) => [
        for (final opt in DuoExclusiveSort.values)
          PopupMenuItem(
            value: opt,
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            child: MenuOptionPill(
              icon: _exclusiveSortIcon(opt),
              label: opt.label(context.l10n),
              selected: vm.exclusiveSort == opt,
              accent: scheme.primary,
              trailingIcon: vm.exclusiveSort == opt
                  ? (vm.exclusiveSortAscending
                        ? AppIcons.arrowUp
                        : AppIcons.arrowDown)
                  : null,
            ),
          ),
      ],
      child: DuoSortTriggerPill(
        label: vm.exclusiveSort.label(context.l10n),
        ascending: vm.exclusiveSortAscending,
        accent: scheme.primary,
      ),
    );
  }

  IconData _exclusiveSortIcon(DuoExclusiveSort opt) {
    switch (opt) {
      case DuoExclusiveSort.score:
        return AppIcons.star;
      case DuoExclusiveSort.communityScore:
        return AppIcons.public;
      case DuoExclusiveSort.updated:
        return AppIcons.update;
      case DuoExclusiveSort.title:
        return AppIcons.sortAlpha;
    }
  }
}
