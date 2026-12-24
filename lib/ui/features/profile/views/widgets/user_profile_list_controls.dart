import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/search/search_row.dart';
import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:anix/ui/features/my_list/views/media_list_filter_sheet.dart';
import 'package:anix/ui/features/my_list/views/widgets/list_active_filters.dart';
import 'package:anix/ui/features/profile/view_models/user_profile_view_model.dart';
import 'package:flutter/material.dart';

/// Controls above another user's list: search, type, filters and sort,
/// status tabs and the active-filter pills.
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchRow(
            controller: searchController,
            hintText: viewModel.listType == MediaType.anime
                ? context.l10n.searchUserAnimeHint(username)
                : context.l10n.searchUserMangaHint(username),
            onChanged: viewModel.setFilterQuery,
            type: viewModel.listType,
            onTypeChanged: viewModel.setListType,
            filterCount: viewModel.activeFilterCount,
            onFilters: () => _openFilters(context),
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
            ListActiveFilters(
              list: viewModel,
              type: viewModel.listType,
              pageInset: 16,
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

  void _openFilters(BuildContext context) {
    showMediaListFilterSheet(
      context: context,
      mediaType: viewModel.listType,
      initialViewMode: viewModel.viewMode,
      initialQuickFilter: viewModel.quickFilter,
      initialFormatFilter: viewModel.formatFilter,
      initialGenreFilters: viewModel.genreFilters,
      initialExcludedGenres: viewModel.excludedGenres,
      initialTags: viewModel.tagFilter,
      initialSortOption: viewModel.sortOption,
      initialSortAscending: viewModel.sortAscending,
      availableFormats: viewModel.availableFormats,
      genreCounts: viewModel.genreCounts,
      loadTagCounts: viewModel.loadTagCounts,
      newEpCount: viewModel.newEpisodesCountInStatus,
      scoreSortLabel: context.l10n.friendScore,
      previewCount: viewModel.previewFilterCount,
      onApply:
          ({
            required quickFilter,
            required formatFilter,
            required genreFilters,
            required excludedGenres,
            required tags,
            required viewMode,
            required sortOption,
            required sortAscending,
          }) => viewModel
            ..setViewMode(viewMode)
            ..applyFilters(
              quickFilter: quickFilter,
              formatFilter: formatFilter,
              genreFilters: genreFilters,
              excludedGenres: excludedGenres,
              tags: tags,
              sortOption: sortOption,
              sortAscending: sortAscending,
            ),
    );
  }
}
