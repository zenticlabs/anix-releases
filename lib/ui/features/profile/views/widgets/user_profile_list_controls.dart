import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/active_filter_pill.dart';
import 'package:anix/ui/core/widgets/menu_option_pill.dart';
import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/media_list_filter_sheet.dart';
import 'package:anix/ui/features/profile/view_models/user_profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Controls above another user's list: search, view mode, filters, type,
/// sort, status chips and the active-filter pills.
class UserProfileListControls extends StatelessWidget {
  const UserProfileListControls({
    super.key,
    required this.viewModel,
    required this.username,
    required this.searchController,
  });

  final UserProfileViewModel viewModel;
  final String username;
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  onChanged: viewModel.setFilterQuery,
                  decoration: InputDecoration(
                    hintText: viewModel.listType == MediaType.anime
                        ? context.l10n.searchUserAnimeHint(username)
                        : context.l10n.searchUserMangaHint(username),
                    prefixIcon: const Icon(AppIcons.search, size: 20),
                    suffixIcon: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: searchController,
                      builder: (context, value, _) {
                        if (value.text.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return IconButton(
                          onPressed: () {
                            searchController.clear();
                            viewModel.setFilterQuery('');
                          },
                          icon: const Icon(AppIcons.close, size: 18),
                          tooltip: context.l10n.clearSearch,
                        );
                      },
                    ),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<ListViewMode>(
                tooltip: context.l10n.viewModeTooltip,
                onSelected: (mode) {
                  HapticFeedback.selectionClick();
                  viewModel.setViewMode(mode);
                },
                itemBuilder: (_) => ListViewMode.values.map((mode) {
                  final active = viewModel.viewMode == mode;
                  return PopupMenuItem(
                    value: mode,
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    height: 44,
                    child: MenuOptionPill(
                      icon: _viewModeIcon(mode),
                      label: mode.label(context.l10n),
                      selected: active,
                      accent: scheme.primary,
                    ),
                  );
                }).toList(),
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: AppTheme.solidBlockDecoration(radius: 14),
                  child: Icon(
                    _viewModeIcon(viewModel.viewMode),
                    size: 20,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Stack(
                children: [
                  IconButton.filledTonal(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      showMediaListFilterSheet(
                        context: context,
                        mediaType: viewModel.listType,
                        initialQuickFilter: viewModel.quickFilter,
                        initialFormatFilter: viewModel.formatFilter,
                        initialGenreFilters: viewModel.genreFilters,
                        initialExcludedGenres: viewModel.excludedGenres,
                        initialSortOption: viewModel.sortOption,
                        initialSortAscending: viewModel.sortAscending,
                        availableFormats: viewModel.availableFormats,
                        genreCounts: viewModel.genreCounts,
                        newEpCount: viewModel.newEpisodesCountInStatus,
                        scoreSortLabel: context.l10n.friendScore,
                        previewCount: viewModel.previewFilterCount,
                        onApply:
                            ({
                              required quickFilter,
                              required formatFilter,
                              required genreFilters,
                              required excludedGenres,
                              required sortOption,
                              required sortAscending,
                            }) => viewModel.applyFilters(
                              quickFilter: quickFilter,
                              formatFilter: formatFilter,
                              genreFilters: genreFilters,
                              excludedGenres: excludedGenres,
                              sortOption: sortOption,
                              sortAscending: sortAscending,
                            ),
                      );
                    },
                    icon: const Icon(AppIcons.filters),
                    tooltip: context.l10n.filters,
                    style: IconButton.styleFrom(
                      padding: const EdgeInsets.all(13),
                      backgroundColor: AppTheme.surfaceElevated,
                      foregroundColor: AppTheme.textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  if (viewModel.hasActiveFilters)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: scheme.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final type in MediaType.values) ...[
                PillTab(
                  label: type == MediaType.anime
                      ? context.l10n.anime
                      : context.l10n.manga,
                  active: viewModel.listType == type,
                  minHeight: 38,
                  onTap: () {
                    if (viewModel.listType == type) return;
                    HapticFeedback.selectionClick();
                    viewModel.setListType(type);
                  },
                ),
                const SizedBox(width: 6),
              ],
              const Spacer(),
              PopupMenuButton<ListSortOption>(
                tooltip: context.l10n.sort,
                onSelected: (opt) {
                  HapticFeedback.selectionClick();
                  viewModel.setSortOption(opt);
                },
                itemBuilder: (_) => ListSorts.forOthers.map((opt) {
                  final active = viewModel.sortOption == opt;
                  final label = opt == ListSortOption.score
                      ? context.l10n.friendScore
                      : opt.label(context.l10n);
                  return PopupMenuItem(
                    value: opt,
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    height: 44,
                    child: MenuOptionPill(
                      icon: listSortIcon(opt),
                      label: label,
                      selected: active,
                      accent: scheme.primary,
                      trailingIcon: active
                          ? (viewModel.sortAscending
                                ? AppIcons.arrowUp
                                : AppIcons.arrowDown)
                          : null,
                    ),
                  );
                }).toList(),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        viewModel.sortAscending
                            ? AppIcons.arrowUp
                            : AppIcons.arrowDown,
                        size: 15,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        viewModel.sortOption == ListSortOption.score
                            ? context.l10n.score
                            : viewModel.sortOption.label(context.l10n),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        AppIcons.dropDown,
                        size: 17,
                        color: AppTheme.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          UnderlineTabs(
            tabs: [
              UnderlineTab(
                context.l10n.filterAll,
                count: viewModel.countForStatus(null),
              ),
              for (final st in _statuses)
                UnderlineTab(
                  st.labelFor(context.l10n, viewModel.listType),
                  count: viewModel.countForStatus(st),
                ),
            ],
            selectedIndex: viewModel.selectedStatus == null
                ? 0
                : _statuses.indexOf(viewModel.selectedStatus!) + 1,
            onSelect: (i) =>
                viewModel.setSelectedStatus(i == 0 ? null : _statuses[i - 1]),
          ),
          if (viewModel.hasActiveFilters) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  if (viewModel.quickFilter != ListQuickFilter.all) ...[
                    ActiveFilterPill(
                      label: viewModel.quickFilter.label(context.l10n),
                      color: scheme.primary,
                      onRemove: () =>
                          viewModel.setQuickFilter(ListQuickFilter.all),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (viewModel.formatFilter != null) ...[
                    ActiveFilterPill(
                      label: mediaFormatLabel(
                        context.l10n,
                        viewModel.formatFilter!,
                        fallbackType: viewModel.listType,
                      ),
                      color: scheme.primary,
                      onRemove: viewModel.clearFormatFilter,
                    ),
                    const SizedBox(width: 6),
                  ],
                  for (final genre in viewModel.genreFilters) ...[
                    ActiveFilterPill(
                      label: genre,
                      color: scheme.secondary,
                      onRemove: () => viewModel.removeGenreFilter(genre),
                    ),
                    const SizedBox(width: 6),
                  ],
                  for (final genre in viewModel.excludedGenres) ...[
                    ActiveFilterPill(
                      label: context.l10n.withoutGenre(genre),
                      color: scheme.secondary,
                      onRemove: () => viewModel.removeExcludedGenre(genre),
                    ),
                    const SizedBox(width: 6),
                  ],
                  ActionChip(
                    label: Text(context.l10n.clearAll),
                    visualDensity: VisualDensity.compact,
                    labelStyle: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textSecondary,
                    ),
                    onPressed: viewModel.clearFilters,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static const _statuses = [
    MediaListStatus.current,
    MediaListStatus.completed,
    MediaListStatus.planning,
    MediaListStatus.paused,
    MediaListStatus.dropped,
  ];

  IconData _viewModeIcon(ListViewMode mode) => switch (mode) {
    ListViewMode.list => AppIcons.viewCards,
    ListViewMode.grid => AppIcons.viewGrid,
  };
}
