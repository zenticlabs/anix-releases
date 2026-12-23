import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/app_tab_header.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/highlight_lockup.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/media_type_selector.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/tab_cover_backdrop.dart';
import 'package:anix/ui/core/widgets/top_picture.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_milestone_watch.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/series_groups_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_status_sheet.dart';
import 'package:anix/ui/features/my_list/views/widgets/list_active_filters.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_discover_prompt.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_empty_state.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_entries_body.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_header_actions.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_highlight.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_planned_prompt.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_search_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_sections.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_signed_out.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_status_fab.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_suggestion_pager.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_card.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MyListView extends StatefulWidget {
  const MyListView({
    super.key,
    required this.viewModel,
    required this.authViewModel,
    this.seriesGroups,
    this.onOpenExplore,
  });

  final MyListViewModel viewModel;
  final AuthViewModel authViewModel;

  /// Groups the seasons of a series in one card; null never does.
  final SeriesGroupsViewModel? seriesGroups;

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

  /// Long enough to read it and reach for the score.
  static const _finishedTime = Duration(milliseconds: 4500);

  final _listKey = GlobalKey();

  /// The suggestion shown where there is nothing to continue.
  final _suggestionPage = ValueNotifier(0);

  /// Under a short, unfiltered list: a planned title to start, else Explore.
  Widget? _promptFor(MyListViewModel vm, int entryCount) {
    final explore = MyListDiscoverPrompt.maybe(
      onOpenExplore: widget.onOpenExplore,
      entryCount: entryCount,
      isFiltering: vm.filterQuery.isNotEmpty || vm.hasActiveFilters,
    );
    final planned = vm.plannedSuggestions;
    // Already suggested in the highlight's place.
    if (vm.highlightSuggestions.isNotEmpty) return null;
    if (explore == null || planned.isEmpty) return explore;
    return MyListPlannedPrompt(
      suggestions: planned,
      onStart: _quickStart,
      onOpenDetails: (entry) => _openDetails(entry.media),
      onOpenPlanned: () => vm.setSelectedStatus(MediaListStatus.planning),
      showSwipeHint: vm.showsSuggestionSwipeHint,
      onSwipeLearned: vm.learnSuggestionSwipe,
    );
  }

  /// The highlight, else the planned suggestions in its place.
  Widget? _topOfList(MyListViewModel vm) {
    final highlight = vm.highlight;
    if (highlight != null) return _highlightFor(highlight);
    final suggestions = vm.highlightSuggestions;
    if (suggestions.isEmpty) return null;
    return MyListSuggestionPager(
      key: ValueKey([for (final e in suggestions) e.id].join(',')),
      suggestions: suggestions,
      plannedCount: vm.startablePlannedCount,
      highlightFor: _highlightFor,
      onOpenPlanned: () => vm.setSelectedStatus(MediaListStatus.planning),
      page: _suggestionPage,
    );
  }

  /// The tab's top picture: the highlight's title, or the suggestion shown.
  Widget _topPicture(MyListViewModel vm, {required bool quiet}) {
    final suggestions = vm.highlightSuggestions;
    final story = vm.coverStory;
    return suggestions.isEmpty
        ? TopPicture(url: story?.bannerImage ?? story?.bestCover, quiet: quiet)
        : MyListSuggestionPager.picture(suggestions, _suggestionPage, quiet);
  }

  Widget _highlightFor(MediaListEntry entry) {
    return MyListHighlight(
      key: ValueKey('highlight_${entry.id}'),
      entry: entry,
      onTap: () => entry.status == MediaListStatus.completed
          ? _openFinished(entry)
          : _openEdit(entry),
      onCoverTap: () => _openDetails(entry.media),
      onQuickPlusOne: () => _quickPlusOne(entry),
      onStart: () => _quickStart(entry),
      onUndoPlusOne: _undoBaselines.containsKey(entry.mediaId)
          ? () => _handleInlineUndo(entry.mediaId)
          : null,
    );
  }

  /// Opens the sheet of the title just finished, which waits for it to close.
  Future<void> _openFinished(MediaListEntry entry) async {
    final id = entry.mediaId;
    _undoTimers.remove(id)?.cancel();
    await _openEdit(entry);
    if (!mounted || !_undoBaselines.containsKey(id)) return;
    final now = widget.viewModel.findEntry(id);
    if (now?.status == MediaListStatus.completed && now?.score == 0) {
      _expireUndo(id, _undoTime);
    } else {
      _clearInlineUndo(id);
    }
  }

  @override
  void dispose() {
    for (final timer in _undoTimers.values) {
      timer.cancel();
    }
    _undoTimers.clear();
    _undoBaselines.clear();
    _searchController.dispose();
    _suggestionPage.dispose();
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

  /// With [finishes], the highlight stays as finished and the undo only
  /// starts to expire once the +1 is saved.
  void _armInlineUndo(MediaListEntry previous, {required bool finishes}) {
    final id = previous.mediaId;
    _undoBaselines.putIfAbsent(id, () => previous);
    _undoTimers.remove(id)?.cancel();
    if (finishes) {
      widget.viewModel.holdAsHighlight(id);
    } else {
      widget.viewModel.hold(id);
      _expireUndo(id, _undoTime);
    }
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
    final finishes =
        total != null &&
        entry.progress + 1 >= total &&
        widget.viewModel.highlight?.mediaId == entry.mediaId;
    _armInlineUndo(entry, finishes: finishes);
    var undoTime = _undoTime;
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

      if (finishes) {
        // Undone while it was being saved.
        if (!_undoBaselines.containsKey(entry.mediaId)) return;
      }
      // The highlight itself says that it is finished.
      final staysAsHighlight =
          finishes && widget.viewModel.highlight?.mediaId == entry.mediaId;
      if (staysAsHighlight) undoTime = _finishedTime;

      if (!staysAsHighlight &&
          updated.status != entry.status &&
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
        _expireUndo(id, undoTime);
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
        final top = _topOfList(vm);
        final isAllView = vm.selectedStatus == null;

        return Scaffold(
          backgroundColor: AppTheme.amoledBlack,
          floatingActionButton: MyListStatusFab(
            label: statusLabel,
            onTap: () {
              HapticFeedback.selectionClick();
              showListStatusSheet(context: context, viewModel: vm);
            },
          ),
          body: TabCoverBackdrop(
            fadeEndAnchor: _listKey,
            anchorOverlap: top == null ? 64 : HighlightLockup.height,
            picture: _topPicture(vm, quiet: top == null),
            child: SafeArea(
              child: Column(
                children: [
                  AppTabHeader(
                    title: context.l10n.myList,
                    trailing: MyListHeaderActions(viewModel: vm),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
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
                    ),
                  ),
                  if (vm.hasActiveFilters) ...[
                    const SizedBox(height: 8),
                    ListActiveFilters(list: vm, type: vm.selectedType),
                  ],
                  const SizedBox(height: 10),
                  if (vm.error != null && vm.allEntries.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: InlineErrorBanner(
                        error: vm.error!,
                        showsSaved: true,
                        onRetry: () => vm.loadLists(forceRefresh: true),
                      ),
                    ),
                  Expanded(
                    key: _listKey,
                    child: Builder(
                      builder: (context) {
                        if (vm.isLoading && vm.allEntries.isEmpty) {
                          return const MyListSkeleton(withHighlight: true);
                        }
                        if (vm.error != null && vm.allEntries.isEmpty) {
                          return ErrorEmptyState(
                            pose: SuriPose.forError(vm.error!),
                            title: context.l10n.listLoadError,
                            message: context.l10n.errorText(vm.error!),
                            actionLabel: context.l10n.tryAgain,
                            onAction: () => vm.loadLists(forceRefresh: true),
                          );
                        }
                        // The only title may be the one just finished.
                        if (entries.isEmpty && top == null) {
                          return MyListEmptyState(
                            viewModel: vm,
                            statusLabel: statusLabel,
                            onClearFilters: () {
                              _searchController.clear();
                              vm.setFilterQuery('');
                              vm.clearFilters();
                            },
                          );
                        }

                        return RefreshIndicator(
                          onRefresh: () => vm.loadLists(forceRefresh: true),
                          child: MyListEntriesBody(
                            // Each list starts at its own top.
                            key: ValueKey((vm.selectedType, vm.selectedStatus)),
                            sections: myListSections(context.l10n, vm, entries),
                            highlight: top,
                            viewMode: vm.viewMode,
                            isAllView: isAllView,
                            discoverPrompt: _promptFor(vm, entries.length),
                            onEdit: _openEdit,
                            onOpenDetails: (entry) => _openDetails(entry.media),
                            onQuickPlusOne: _quickPlusOne,
                            onStart: _quickStart,
                            seriesCardFor: _seriesCardFor,
                            undoFor: (entry) =>
                                _undoBaselines.containsKey(entry.mediaId)
                                ? () => _handleInlineUndo(entry.mediaId)
                                : null,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
