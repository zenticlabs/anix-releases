import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/menu_option_pill.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:anix/ui/features/duo/view_models/duo_view_model.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_list_shared.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_search_controls_row.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_shared_list_card.dart';
import 'package:flutter/material.dart';

/// The Duo "Em Comum" tab: titles both users have, with search, filters and sort, as slivers.
class DuoSharedSection extends StatelessWidget {
  const DuoSharedSection({
    super.key,
    required this.shownAt,
    required this.viewModel,
    required this.comparison,
    required this.searchController,
    required this.onOpenMedia,
  });

  final DuoViewModel viewModel;
  final DuoComparison comparison;
  final TextEditingController searchController;
  final ValueChanged<Media> onOpenMedia;

  /// When this tab was shown, for the cards' staggered entrance.
  final DateTime shownAt;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final comp = comparison;
    final scheme = Theme.of(context).colorScheme;
    if (comp.shared.isEmpty) {
      return SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: ErrorEmptyState(
              pose: SuriPose.duoApart,
              title: context.l10n.duoNoSharedTitle,
              message: context.l10n.duoNoSharedMessage,
            ),
          ),
        ],
      );
    }

    final items = vm.filteredShared;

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
                  hintText: context.l10n.duoSearchSharedHint,
                  onQueryChanged: vm.setSharedQuery,
                  hasActiveFilters: vm.sharedAttributes.isActive,
                  onTapFilter: () => showDuoAttributeFilterSheet(
                    context,
                    title: context.l10n.duoFilterShared,
                    mediaType: vm.selectedType,
                    availableFormats: vm.availableSharedFormats,
                    genreCounts: vm.sharedGenreCounts,
                    loadTagCounts: vm.loadSharedTagCounts,
                    initial: vm.sharedAttributes,
                    onApply: vm.setSharedAttributes,
                  ),
                ),
                if (vm.sharedAttributes.isActive) ...[
                  const SizedBox(height: 8),
                  buildDuoActiveFilters(
                    context,
                    mediaType: vm.selectedType,
                    filter: vm.sharedAttributes,
                    onChanged: vm.setSharedAttributes,
                  ),
                ],
                const SizedBox(height: 10),
                UnderlineTabs(
                  tabs: [
                    for (final filter in DuoSharedFilter.values)
                      UnderlineTab(filter.label(context.l10n)),
                  ],
                  selectedIndex: DuoSharedFilter.values.indexOf(
                    vm.sharedFilter,
                  ),
                  onSelect: (i) =>
                      vm.setSharedFilter(DuoSharedFilter.values[i]),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      context.l10n.titlesCount(items.length),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                    const Spacer(),
                    _buildSharedSortButton(context, vm, scheme),
                  ],
                ),
                ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _Who(
                        name: context.l10n.you,
                        avatarUrl: comp.me.avatarUrl,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 12),
                      _Who(
                        name: comp.friend.name,
                        avatarUrl: comp.friend.avatarUrl,
                        color: scheme.secondary,
                        trailing: true,
                      ),
                    ],
                  ),
                ],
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
                final item = items[index];
                return DuoSharedListCard(
                  key: ValueKey('duo_shared_${item.media.id}'),
                  item: item,
                  comparison: comp,
                  onTap: () => onOpenMedia(item.media),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildSharedSortButton(
    BuildContext context,
    DuoViewModel vm,
    ColorScheme scheme,
  ) {
    return PopupMenuButton<DuoSharedSort>(
      onSelected: vm.setSharedSort,
      tooltip: context.l10n.sort,
      itemBuilder: (_) => [
        for (final opt in DuoSharedSort.values)
          PopupMenuItem(
            value: opt,
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            child: MenuOptionPill(
              icon: _sharedSortIcon(opt),
              label: opt.label(context.l10n),
              selected: vm.sharedSort == opt,
              accent: scheme.primary,
              trailingIcon: vm.sharedSort == opt
                  ? (vm.sharedSortAscending
                        ? AppIcons.arrowUp
                        : AppIcons.arrowDown)
                  : null,
            ),
          ),
      ],
      child: DuoSortTriggerPill(
        label: vm.sharedSort.label(context.l10n),
        ascending: vm.sharedSortAscending,
        accent: scheme.primary,
      ),
    );
  }

  IconData _sharedSortIcon(DuoSharedSort opt) {
    switch (opt) {
      case DuoSharedSort.agreement:
        return AppIcons.heart;
      case DuoSharedSort.disagreement:
        return AppIcons.compare;
      case DuoSharedSort.myScore:
        return AppIcons.personFilled;
      case DuoSharedSort.friendScore:
        return AppIcons.people;
      case DuoSharedSort.title:
        return AppIcons.sortAlpha;
    }
  }
}

/// Whose scores sit on this side of the face-to-face list.
class _Who extends StatelessWidget {
  const _Who({
    required this.name,
    required this.avatarUrl,
    required this.color,
    this.trailing = false,
  });

  final String name;
  final String? avatarUrl;
  final Color color;
  final bool trailing;

  @override
  Widget build(BuildContext context) {
    final avatar = ClipOval(
      child: MediaCover(imageUrl: avatarUrl, width: 28, height: 28),
    );
    final label = Flexible(
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
    return Expanded(
      child: Row(
        mainAxisAlignment: trailing
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: trailing
            ? [label, const SizedBox(width: 8), avatar]
            : [avatar, const SizedBox(width: 8), label],
      ),
    );
  }
}
