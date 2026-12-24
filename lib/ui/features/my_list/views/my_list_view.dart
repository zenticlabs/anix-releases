import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/app_tab_header.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/media_type_selector.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_milestone_watch.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/series_groups_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/list_active_filters.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_discover_prompt.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_empty_state.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_entries_body.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_header_actions.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_page.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_planned_prompt.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_search_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_sections.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_signed_out.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_card.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_shared.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MyListView extends StatefulWidget {
  const MyListView({
    super.key,
    required this.viewModel,
    required this.authViewModel,
    this.seriesGroups,
    this.onOpenExplore,
    this.profileViewModel,
  });

  final MyListViewModel viewModel;
  final AuthViewModel authViewModel;

  /// Groups the seasons of a series in one card; null never does.
  final SeriesGroupsViewModel? seriesGroups;

  /// The viewer's picture, for the top of the tab.
  final ProfileViewModel? profileViewModel;

  /// Switches the shell to the Explore tab (offered under short lists).
  final VoidCallback? onOpenExplore;

  @override
  State<MyListView> createState() => _MyListViewState();
}

class _MyListViewState extends State<MyListView> {
  final _searchController = TextEditingController();
  final Map<int, MediaListEntry> _undoBaselines = <int, MediaListEntry>{};
  final Map<int, Timer> _undoTimers = <int, Timer>{};

  static const _undoTime = Duration(milliseconds: 3500);

  /// Under an unfiltered list that is short or has nothing to continue: a
  /// planned title to start; under a short one without any, Explore.
  Widget? _promptFor(MyListViewModel vm, int entryCount) {
    final isFiltering = vm.filterQuery.isNotEmpty || vm.hasActiveFilters;
    final explore = MyListDiscoverPrompt.maybe(
      onOpenExplore: widget.onOpenExplore,
      entryCount: entryCount,
      isFiltering: isFiltering,
    );
    final planned = vm.plannedSuggestions;
    final offersPlanned =
        explore != null || (!isFiltering && vm.hasNothingToContinue);
    if (!offersPlanned || planned.isEmpty) return explore;
    return MyListPlannedPrompt(
      suggestions: planned,
      onStart: _quickStart,
      onOpenDetails: (entry) => _openDetails(entry.media),
      onOpenPlanned: () => vm.setSelectedStatus(MediaListStatus.planning),
      showSwipeHint: vm.showsSuggestionSwipeHint,
      onSwipeLearned: vm.learnSuggestionSwipe,
    );
  }

  @override
  void dispose() {
    for (final timer in _undoTimers.values) {
      timer.cancel();
    }
    _undoTimers.clear();
    _undoBaselines.clear();
    _searchController.dispose();
    super.dispose();
  }

  void _openDetails(Media media) {
    AppRoutes.mediaDetail(context, media);
  }

  Future<void> _openEdit(MediaListEntry entry) {
    return AppRoutes.editEntry(
      context,
      media: entry.media,
      existingEntry: entry,
      onOpenDetails: () {
        if (mounted) _openDetails(entry.media);
      },
    );
  }

  Future<void> _undoEntry(MediaListEntry previous) async {
    try {
      await widget.viewModel.restoreEntry(previous);
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    }
  }

  void _armInlineUndo(MediaListEntry previous) {
    final id = previous.mediaId;
    _undoBaselines.putIfAbsent(id, () => previous);
    _undoTimers.remove(id)?.cancel();
    widget.viewModel.hold(id);
    _expireUndo(id, _undoTime);
    if (mounted) setState(() {});
  }

  void _expireUndo(int mediaId, Duration time) {
    _undoTimers.remove(mediaId)?.cancel();
    _undoTimers[mediaId] = Timer(time, () {
      if (mounted) _clearInlineUndo(mediaId);
    });
  }

  void _clearInlineUndo(int mediaId) {
    _undoTimers.remove(mediaId)?.cancel();
    final removed = _undoBaselines.remove(mediaId) != null;
    widget.viewModel.release(mediaId);
    if (removed && mounted) {
      setState(() {});
    }
  }

  Future<void> _handleInlineUndo(int mediaId) async {
    unawaited(HapticFeedback.selectionClick());
    _undoTimers.remove(mediaId)?.cancel();
    final baseline = _undoBaselines.remove(mediaId);
    widget.viewModel.release(mediaId);
    if (mounted) setState(() {});
    if (baseline != null) {
      await _undoEntry(baseline);
    }
  }

  Future<void> _quickPlusOne(MediaListEntry entry) async {
    final total = entry.media.totalUnits;
    if (total != null && entry.progress >= total) return;

    unawaited(HapticFeedback.lightImpact());
    final hadBaseline = _undoBaselines.containsKey(entry.mediaId);
    _armInlineUndo(entry);
    final milestoneWatch = ListMilestoneWatch(
      widget.viewModel,
      entry.media.type,
    );
    try {
      final updated = await widget.viewModel.incrementProgress(entry);
      if (!mounted) return;
      final milestone = milestoneWatch.check();

      if (updated.progress == entry.progress &&
          updated.status == entry.status) {
        if (!hadBaseline) {
          _clearInlineUndo(entry.mediaId);
        }
        return;
      }

      if (updated.status != entry.status &&
          widget.viewModel.selectedStatus != null) {
        final baseline = _undoBaselines[entry.mediaId] ?? entry;
        _clearInlineUndo(entry.mediaId);
        showAppSnackBar(
          context,
          milestone?.message(context.l10n) ??
              context.l10n.movedTo(
                updated.media.title.userPreferred,
                updated.status.labelFor(context.l10n, updated.media.type),
              ),
          type: AppSnackBarType.success,
          actionLabel: context.l10n.undo,
          onAction: () => _undoEntry(baseline),
          pose: milestone != null || updated.status == MediaListStatus.completed
              ? SuriPose.cheering
              : null,
        );
      } else if (milestone != null) {
        showAppSnackBar(
          context,
          milestone.message(context.l10n),
          type: AppSnackBarType.success,
          pose: SuriPose.cheering,
        );
      }
    } catch (e) {
      if (!hadBaseline) {
        _clearInlineUndo(entry.mediaId);
      }
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    } finally {
      final id = entry.mediaId;
      if (mounted &&
          _undoBaselines.containsKey(id) &&
          !_undoTimers.containsKey(id)) {
        _expireUndo(id, _undoTime);
      }
    }
  }

  Future<void> _quickStart(MediaListEntry entry) async {
    unawaited(HapticFeedback.lightImpact());
    try {
      final updated = await widget.viewModel.startEntry(entry);
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.movedTo(
          updated.media.title.userPreferred,
          updated.status.labelFor(context.l10n, updated.media.type),
        ),
        type: AppSnackBarType.success,
        actionLabel: context.l10n.undo,
        onAction: () => _undoEntry(entry),
      );
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Widget? _seriesCardFor(MediaListEntry entry) {
    final series = widget.seriesGroups;
    final group = series?.cardGroupOf(entry);
    if (series == null || group == null) return null;
    return SeriesSpots(
      key: ValueKey('series_${group.id}'),
      child: Builder(
        builder: (context) => SeriesCard(
          group: group,
          onTap: () => unawaited(AppRoutes.series(context, group)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final series = widget.seriesGroups;
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.viewModel,
        widget.authViewModel,
        ?series,
        ?widget.profileViewModel,
      ]),
      builder: (context, _) {
        final vm = widget.viewModel;
        final filtered = vm.filteredEntries;
        final entries = series?.collapse(filtered) ?? filtered;
        final isAuthenticated = widget.authViewModel.session.isAuthenticated;

        if (!isAuthenticated) {
          return MyListSignedOut(
            onSignIn: widget.authViewModel.launchAniListOAuth,
          );
        }

        final statusLabel =
            vm.customList ??
            vm.selectedStatus?.labelFor(context.l10n, vm.selectedType) ??
            context.l10n.all;
        final isAllView = vm.selectedStatus == null;

        final tools = Row(
          children: [
            Expanded(
              child: MyListSearchField(
                controller: _searchController,
                viewModel: vm,
              ),
            ),
            const SizedBox(width: 8),
            MediaTypeSelector(
              selected: vm.selectedType,
              onChanged: vm.setSelectedType,
              compact: true,
            ),
          ],
        );
        Widget body(List<MyListSection> sections) => MyListEntriesBody(
          // Each list starts at its own top.
          key: ValueKey((vm.selectedType, vm.selectedStatus)),
          sections: sections,
          viewMode: vm.viewMode,
          isAllView: isAllView,
          discoverPrompt: _promptFor(vm, entries.length),
          onEdit: _openEdit,
          onOpenDetails: (entry) => _openDetails(entry.media),
          onQuickPlusOne: _quickPlusOne,
          onStart: _quickStart,
          seriesCardFor: _seriesCardFor,
          undoFor: (entry) => _undoBaselines.containsKey(entry.mediaId)
              ? () => _handleInlineUndo(entry.mediaId)
              : null,
        );
        final emptyState = MyListEmptyState(
          viewModel: vm,
          statusLabel: statusLabel,
          onClearFilters: () {
            _searchController.clear();
            vm.setFilterQuery('');
            vm.clearFilters();
          },
        );
        if (vm.allEntries.isNotEmpty) {
          return MyListPage(
            viewModel: vm,
            entries: entries,
            avatarUrl: widget.profileViewModel?.profile?.avatarUrl,
            tools: tools,
            banners: [
              if (vm.hasActiveFilters)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListActiveFilters(list: vm, type: vm.selectedType),
                ),
              if (vm.error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: InlineErrorBanner(
                    error: vm.error!,
                    showsSaved: true,
                    onRetry: () => vm.loadLists(forceRefresh: true),
                  ),
                ),
            ],
            bodyFor: body,
            emptyState: emptyState,
          );
        }

        return Scaffold(
          backgroundColor: AppTheme.amoledBlack,
          body: SafeArea(
            child: Column(
              children: [
                AppTabHeader(
                  title: context.l10n.myList,
                  trailing: MyListHeaderActions(viewModel: vm),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: tools,
                ),
                const SizedBox(height: 10),
                Expanded(child: _withoutTitles(vm, emptyState)),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Loading, failed, or a list with no titles at all.
  Widget _withoutTitles(MyListViewModel vm, Widget emptyState) {
    if (vm.isLoading) return const MyListSkeleton();
    if (vm.error != null) {
      return ErrorEmptyState(
        pose: SuriPose.forError(vm.error!),
        title: context.l10n.listLoadError,
        message: context.l10n.errorText(vm.error!),
        actionLabel: context.l10n.tryAgain,
        onAction: () => vm.loadLists(forceRefresh: true),
      );
    }
    return RefreshIndicator(
      onRefresh: () => vm.loadLists(forceRefresh: true),
      child: ListView(children: [const SizedBox(height: 90), emptyState]),
    );
  }
}
