import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_state.dart';
import 'package:flutter/material.dart';

/// What the open list says when it has no title to show, each in its own way.
/// With nothing being watched it offers the best planned title, which
/// [pickBuilder] draws.
class MyListEmpty extends StatelessWidget {
  const MyListEmpty({
    super.key,
    required this.viewModel,
    required this.pickBuilder,
    required this.onExplore,
    required this.onImport,
  });

  final MyListViewModel viewModel;
  final Widget Function(MediaListEntry entry) pickBuilder;

  /// Opens Explore, searching for the text when there is one.
  final ValueChanged<String?> onExplore;
  final VoidCallback onImport;

  /// No title of any kind, as far as is known.
  bool get _isNewAccount =>
      MediaType.values.every((type) => viewModel.entriesFor(type).isEmpty);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = viewModel;
    if (vm.hasActiveFilters) {
      return MyListState(
        pose: SuriPose.searchNoResults,
        title: l10n.stateNoMatch,
        message: l10n.stateNoMatchBody,
        actions: [
          (
            label: l10n.clearFilters,
            icon: null,
            onTap: vm.clearFilters,
            isMain: true,
          ),
        ],
      );
    }
    final query = vm.filterQuery.trim();
    if (query.isNotEmpty) {
      return MyListState(
        pose: SuriPose.searchNoResults,
        title: l10n.stateNotOnList,
        message: l10n.nothingFoundFor(query),
        actions: [
          (
            label: l10n.stateSearchInExplore,
            icon: AppIcons.navExploreOutline,
            onTap: () => onExplore(query),
            isMain: true,
          ),
        ],
      );
    }
    if (vm.customList != null) {
      return MyListState(pose: SuriPose.emptyList, title: l10n.emptyList);
    }
    final explore = (
      label: l10n.goToExplore,
      icon: AppIcons.navExploreOutline,
      onTap: () => onExplore(null),
      isMain: true,
    );
    final status = vm.selectedStatus;
    if (status == null || status == MediaListStatus.current && _isNewAccount) {
      return MyListState(
        pose: _isNewAccount ? SuriPose.importingList : SuriPose.emptyList,
        title: l10n.stateListEmpty,
        message: l10n.stateListEmptyBody,
        actions: [
          explore,
          (
            label: l10n.importFromMal,
            icon: null,
            onTap: onImport,
            isMain: false,
          ),
        ],
      );
    }
    final pick = status == MediaListStatus.current ? vm.bestPlanned : null;
    if (pick != null) return _withPick(context, pick);
    return switch (status) {
      MediaListStatus.current || MediaListStatus.repeating => MyListState(
        pose: SuriPose.notebook,
        title: l10n.stateNothingInProgress,
        message: vm.selectedType == MediaType.manga
            ? l10n.stateFindToRead
            : l10n.stateFindToWatch,
        actions: [explore],
      ),
      MediaListStatus.planning => MyListState(
        pose: SuriPose.notebook,
        title: l10n.stateNothingPlanned,
        message: l10n.stateNothingPlannedBody,
        actions: [explore],
      ),
      MediaListStatus.completed => MyListState(
        pose: SuriPose.saved,
        title: l10n.stateNothingFinished,
        message: l10n.stateNothingFinishedBody,
      ),
      MediaListStatus.paused => MyListState(
        pose: SuriPose.allCaughtUp,
        title: l10n.stateNothingPaused,
        message: l10n.stateNothingPausedBody,
      ),
      MediaListStatus.dropped => MyListState(
        pose: SuriPose.cheering,
        title: l10n.stateNothingDropped,
        message: l10n.stateNothingDroppedBody,
      ),
    };
  }

  Widget _withPick(BuildContext context, MediaListEntry pick) {
    final l10n = context.l10n;
    final planned = viewModel.countForStatus(MediaListStatus.planning);
    return Column(
      children: [
        MyListState(
          pose: SuriPose.notebook,
          title: l10n.stateNothingInProgress,
          message: l10n.stateStartPlanned(planned),
          hasMore: true,
        ),
        pickBuilder(pick),
        if (planned > 1)
          MyListStateButton(
            action: (
              label: l10n.stateSeeAllPlanned(planned),
              icon: null,
              onTap: () =>
                  viewModel.setSelectedStatus(MediaListStatus.planning),
              isMain: false,
            ),
          ),
      ],
    );
  }
}
