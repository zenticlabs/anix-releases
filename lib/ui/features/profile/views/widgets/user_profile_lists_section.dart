import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_grid_card.dart';
import 'package:anix/ui/features/profile/view_models/user_profile_view_model.dart';
import 'package:anix/ui/features/profile/views/friend_list_widgets.dart';
import 'package:anix/ui/features/profile/views/widgets/user_profile_list_controls.dart';
import 'package:flutter/material.dart';

/// The "Lists" tab of another user's profile: search, view mode, filters,
/// sort and the entries (with quick "add to planning"), as slivers.
class UserProfileListsSection extends StatelessWidget {
  const UserProfileListsSection({
    super.key,
    required this.viewModel,
    required this.data,
    required this.searchController,
    required this.myListViewModel,
    required this.canQuickAdd,
    required this.myScoreFormat,
    required this.useDynamicCoverTheme,
    required this.onOpenMedia,
    required this.onQuickAdd,
  });

  final UserProfileViewModel viewModel;
  final FullUserProfileData data;
  final TextEditingController searchController;
  final MyListViewModel myListViewModel;
  final bool canQuickAdd;
  final String myScoreFormat;
  final bool useDynamicCoverTheme;
  final ValueChanged<Media> onOpenMedia;
  final ValueChanged<Media> onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final entries = viewModel.allEntries;
    final filtered = viewModel.filteredEntries;
    final isLoading = viewModel.isLoadingList(viewModel.listType);
    final error = viewModel.listError(viewModel.listType);
    final useDynamicCover = useDynamicCoverTheme;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: UserProfileListControls(
            viewModel: viewModel,
            username: data.profile.name,
            searchController: searchController,
          ),
        ),
        if (isLoading && entries.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            ),
          )
        else if (error != null && entries.isEmpty)
          SliverToBoxAdapter(
            child: ErrorEmptyState(
              pose: SuriPose.forError(error),
              title: context.l10n.listLoadError,
              message: context.l10n.errorText(error),
              actionLabel: context.l10n.tryAgain,
              onAction: () =>
                  viewModel.loadUserList(viewModel.listType, force: true),
            ),
          )
        else if (filtered.isEmpty)
          SliverToBoxAdapter(
            child: ErrorEmptyState(
              pose:
                  viewModel.filterQuery.isNotEmpty || viewModel.hasActiveFilters
                  ? SuriPose.adjustingFilters
                  : SuriPose.emptyList,
              title: context.l10n.emptyList,
              message:
                  viewModel.filterQuery.isNotEmpty || viewModel.hasActiveFilters
                  ? context.l10n.noTitlesMatchFilters
                  : context.l10n.noTitlesInStatus,
              actionLabel:
                  viewModel.filterQuery.isNotEmpty || viewModel.hasActiveFilters
                  ? context.l10n.clearFilters
                  : null,
              onAction:
                  viewModel.filterQuery.isNotEmpty || viewModel.hasActiveFilters
                  ? () {
                      searchController.clear();
                      viewModel.setFilterQuery('');
                      viewModel.clearFilters();
                    }
                  : null,
            ),
          )
        else ...[
          if (error != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: InlineErrorBanner(
                  error: error,
                  onRetry: () =>
                      viewModel.loadUserList(viewModel.listType, force: true),
                ),
              ),
            ),
          ..._buildListItemsSlivers(
            context: context,
            filtered: filtered,
            friendScoreFormat: data.profile.scoreFormat,
            myScoreFormat: myScoreFormat,
            canQuickAdd: canQuickAdd,
            useDynamicCover: useDynamicCover,
          ),
        ],
      ],
    );
  }

  List<Widget> _buildListItemsSlivers({
    required BuildContext context,
    required List<MediaListEntry> filtered,
    required String friendScoreFormat,
    required String myScoreFormat,
    required bool canQuickAdd,
    required bool useDynamicCover,
  }) {
    switch (viewModel.viewMode) {
      case ListViewMode.list:
        return [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final e = filtered[index];
                final myEntry = myListViewModel.findEntry(e.mediaId);
                return FriendListEntryCard(
                  key: ValueKey('friend_list_${e.id}'),
                  entry: e,
                  friendScoreFormat: friendScoreFormat,
                  myEntry: myEntry,
                  myScoreFormat: myScoreFormat,
                  useDynamicCoverTheme: useDynamicCover,
                  onTap: () => onOpenMedia(e.media),
                  onQuickPlan: canQuickAdd && myEntry == null
                      ? () => onQuickAdd(e.media)
                      : null,
                );
              },
            ),
          ),
        ];
      case ListViewMode.grid:
        return [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid.builder(
              gridDelegate: EntryGridCard.gridDelegate(context),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final e = filtered[index];
                return EntryGridCard(
                  key: ValueKey('friend_grid_${e.id}'),
                  entry: e,
                  onTap: () => onOpenMedia(e.media),
                  onLongPress: () => onOpenMedia(e.media),
                );
              },
            ),
          ),
        ];
    }
  }
}
