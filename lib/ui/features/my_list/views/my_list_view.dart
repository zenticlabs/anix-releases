import 'dart:async';

import 'package:anix/domain/models/list_moment.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_found_elsewhere.dart';
import 'package:anix/ui/features/my_list/view_models/list_moment_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/view_models/list_order_keeper.dart';
import 'package:anix/ui/features/my_list/view_models/list_parts_keeper.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/series_groups_view_model.dart';
import 'package:anix/ui/features/my_list/views/finished_titles_offer.dart';
import 'package:anix/ui/features/my_list/views/my_list_filter_sheet.dart';
import 'package:anix/ui/features/my_list/views/my_list_flights.dart';
import 'package:anix/ui/features/my_list/views/my_list_series.dart';
import 'package:anix/ui/features/my_list/views/widgets/list_active_filters.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_empty.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_failed.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_finished_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_follow.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_found.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_frame.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_header.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_moment.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_rows.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_saved_strip.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_signed_out.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_skeleton.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_status_tabs.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_summary_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_texts.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_top_line.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';

/// The viewer's list: a tab per status, what is left at a glance and one tap
/// to mark an episode.
class MyListView extends StatefulWidget {
  const MyListView({
    super.key,
    required this.viewModel,
    required this.moves,
    required this.moments,
    required this.authViewModel,
    required this.onOpenExplore,
    this.seriesGroups,
    this.profileViewModel,
    this.arrives,
  });

  final MyListViewModel viewModel;
  final ListMoves moves;
  final ListMomentViewModel moments;
  final AuthViewModel authViewModel;

  /// Explore, searching for the text when there is one.
  final ValueChanged<String?> onOpenExplore;

  /// Joins the seasons of a series in one row; null never does.
  final SeriesGroupsViewModel? seriesGroups;

  /// The viewer's picture, for the top.
  final ProfileViewModel? profileViewModel;

  /// Whether the titles come now for the first time of all.
  final ValueGetter<bool>? arrives;

  @override
  State<MyListView> createState() => MyListViewState();
}

class MyListViewState extends State<MyListView>
    with MyListFlights<MyListView>, MyListSeries<MyListView> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  bool _isSearching = false;

  final _order = ListOrderKeeper();
  final _found = ListFoundElsewhere();
  final _parts = ListPartsKeeper();
  bool _isRetrying = false;
  int _refreshes = 0;

  bool _isOnScreen = true;
  bool _isOnTop = true;

  MyListViewModel get _vm => widget.viewModel;

  @override
  MyListViewModel get viewModel => widget.viewModel;
  @override
  SeriesGroupsViewModel? get seriesGroups => widget.seriesGroups;
  @override
  ListMoves get moves => widget.moves;
  @override
  int? get celebrated => switch (widget.moments.current) {
    RoundNumberMoment(:final goal, isReached: true) => goal,
    _ => null,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isOnScreen = TickerMode.valuesOf(context).enabled;
    final isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    // Under a page opened from it the list waits as it was; what changed there
    // takes its place once back.
    if (!_isOnTop && isOnTop) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.moves.catchUp();
      });
    }
    _isOnTop = isOnTop;
    if (!_isOnScreen && isOnScreen) widget.moments.reopen();
    // Left for another tab: what was marked takes its place meanwhile.
    if (_isOnScreen && !isOnScreen && isOnTop) {
      _order.forget();
      _found.forget();
      _parts.forget();
      closeSeries();
    }
    _isOnScreen = isOnScreen;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  static const _statuses = [
    MediaListStatus.current,
    MediaListStatus.planning,
    MediaListStatus.completed,
    MediaListStatus.paused,
    MediaListStatus.dropped,
    MediaListStatus.repeating,
    null,
  ];

  /// Rewatching only when it has titles.
  @override
  List<MediaListStatus?> get shownStatuses => [
    for (final status in _statuses)
      if (status != MediaListStatus.repeating ||
          status == _vm.selectedStatus ||
          _vm.countForStatus(status) > 0)
        status,
  ];

  /// Also from a tap on the List's tab, once at the top.
  void openSearch() {
    setState(() => _isSearching = true);
    _searchFocus.requestFocus();
  }

  void _closeSearch() {
    _searchFocus.unfocus();
    _searchController.clear();
    _vm.setFilterQuery('');
    setState(() => _isSearching = false);
  }

  /// The other type has its own titles: the search does not follow.
  void _changeType(MediaType type) {
    if (type == _vm.selectedType) return;
    if (_isSearching) _closeSearch();
    _vm.setSelectedType(type);
  }

  Future<void> _refresh() async {
    await _vm.loadLists(forceRefresh: true);
    if (!mounted) return;
    widget.moments.reopen();
    setState(() => _refreshes++);
  }

  /// Nothing typed nor filtered hides a title.
  bool get _isWhole => _vm.filterQuery.isEmpty && !_vm.hasActiveFilters;

  /// With another one, the titles take their order anew.
  Object get _orderKey => (
    _vm.selectedType,
    _vm.selectedStatus,
    _vm.customList,
    (_vm.sortOption, _vm.sortAscending),
    (_vm.filterQuery, _vm.filterKey),
    _vm.hasLoadedType(_vm.selectedType),
    // Series take their places once it is known which titles are one.
    // What was marked takes its own when it can no longer be undone.
    (_refreshes, widget.moves.rounds, widget.seriesGroups?.grouping),
  );

  /// The titles in the order they had when it was last taken. It opens with the
  /// one to go on from: the last marked, or today's pick of the planned.
  List<MediaListEntry> _entries() {
    final series = widget.seriesGroups;
    MediaListEntry standIn(MediaListEntry entry) =>
        series?.cardGroupOf(entry)?.asEntry ?? entry;
    // Marking an episode moves no title: most changes need nothing sorted.
    final held = _order.refresh(
      _orderKey,
      _vm.matchingEntries.map(standIn),
      leaving: widget.moves.leaving,
    );
    if (held != null) return held;
    final titles = _vm.filteredEntries;
    final fresh = [
      for (final entry in series?.collapse(titles) ?? titles) standIn(entry),
    ];
    final first = !_isWhole || _vm.customList != null
        ? null
        : switch (_vm.selectedStatus) {
            MediaListStatus.current ||
            MediaListStatus.repeating => MediaListQuery.latest([
              for (final entry in fresh)
                if (entry.canStep) entry,
            ])?.mediaId,
            MediaListStatus.planning => _vm.firstPlanned?.mediaId,
            _ => null,
          };
    return _order.arrange(
      _orderKey,
      fresh,
      leaving: widget.moves.leaving,
      firstId: first,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      _vm,
      widget.moves,
      widget.moments,
      widget.authViewModel,
      // May come after the list: with the profile.
      ScoreScale.notifier,
      ?widget.seriesGroups,
    ]),
    builder: (context, _) {
      if (!widget.authViewModel.session.isAuthenticated) {
        return MyListSignedOut(
          onSignIn: widget.authViewModel.launchAniListOAuth,
        );
      }
      return Scaffold(
        backgroundColor: HorizonColors.page,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _header(context),
              MyListStatusTabs(
                tabsKey: tabs,
                viewModel: _vm,
                moves: widget.moves,
                statuses: shownStatuses,
                isKnown: _isKnown,
              ),
              if (_isKnown && (_isRetrying || _vm.error != null))
                MyListSavedStrip(
                  error: _isRetrying ? null : _vm.error,
                  onRetry: _retry,
                ),
              Expanded(child: MyListUnderTabs(child: _body(context))),
            ],
          ),
        ),
      );
    },
  );

  Widget _header(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.profileViewModel]),
    builder: (context, _) => MyListHeader(
      type: _vm.selectedType,
      onType: _changeType,
      avatarUrl: widget.profileViewModel?.profile?.avatarUrl,
      avatarLabel: context.l10n.friendsLists,
      onAvatar: () => AppRoutes.friendsLists(context),
      search: (
        isOpen: _isSearching,
        controller: _searchController,
        focusNode: _searchFocus,
        onChanged: _vm.setFilterQuery,
        onOpen: openSearch,
        onClose: _closeSearch,
      ),
      hasFilters: _vm.hasActiveFilters,
      onFilters: () => showMyListFilterSheet(
        context: context,
        list: _vm,
        type: _vm.selectedType,
        sorts: _vm.sortOptions,
        hasLayouts: true,
      ),
    ),
  );

  /// Whether the open type's titles are here, saved ones included.
  bool get _isKnown =>
      _vm.allEntries.isNotEmpty || _vm.hasLoadedType(_vm.selectedType);

  Widget _body(BuildContext context) {
    if (!_isKnown) {
      final error = _vm.isLoading ? null : _vm.error;
      return Padding(
        padding: const EdgeInsets.only(top: MyListUnderTabs.room),
        child: error == null
            ? MyListSkeleton(layout: _vm.viewMode)
            : SingleChildScrollView(
                primary: true,
                child: MyListFailed(error: error, onRetry: _refresh),
              ),
      );
    }
    var entries = _entries();
    final parts = _vm.isInParts
        ? _parts.split(_orderKey, entries, partOf: widget.moves.partOf)
        : null;
    if (parts != null) entries = [for (final part in parts) ...part.entries];
    final found = _found.search(_vm, shownStatuses);
    return RefreshIndicator(
      onRefresh: _refresh,
      edgeOffset: MyListUnderTabs.room,
      child: MyListFadeIn(
        // Each list comes up whole, at its own top.
        key: ValueKey((_vm.selectedType, _vm.selectedStatus, _vm.customList)),
        arrives: widget.arrives?.call() ?? false,
        child: MyListFollow(
          list: _vm,
          moves: _parts.moves + widget.moves.rounds,
          order: [for (final entry in entries) entry.mediaId],
          child: found.isNotEmpty
              ? MyListFound(
                  groups: found,
                  viewModel: _vm,
                  banners: [
                    _summary(entries, context.l10n.stateNothingIn(_listName)),
                  ],
                  rowBuilder: _guestRow,
                )
              : entries.isEmpty
              ? ListView(
                  primary: true,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                    bottom: 24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    if (_vm.hasActiveFilters)
                      _summary(entries)
                    else
                      const SizedBox(height: MyListUnderTabs.room),
                    MyListEmpty(
                      viewModel: _vm,
                      pickBuilder: (entry) => _guestRow(entry, isPick: true),
                      onExplore: widget.onOpenExplore,
                      onImport: _import,
                    ),
                  ],
                )
              : MyListRows(
                  entries: entries,
                  parts: parts,
                  viewModel: _vm,
                  moves: widget.moves,
                  banners: _banners(entries),
                  seriesFor: seriesFor,
                  onEdit: edit,
                  onOpenDetails: _openDetails,
                  onStep: step,
                  onStart: start,
                  onUndo: _undo,
                ),
        ),
      ),
    );
  }

  String get _listName =>
      _vm.customList ??
      _vm.selectedStatus?.labelFor(context.l10n, _vm.selectedType) ??
      context.l10n.all;

  /// A title of another list, shown in this one; it goes nowhere from here.
  Widget _guestRow(MediaListEntry entry, {bool isPick = false}) {
    final id = entry.mediaId;
    return MyListRow(
      key: ValueKey(id),
      entry: widget.moves.shown(entry),
      move: widget.moves.moveOf(id),
      layout: _vm.viewMode.hasCards ? _vm.viewMode : ListViewMode.list,
      isLarge: isPick,
      isBestPick: isPick,
      canUndo: widget.moves.canUndo(id),
      onTap: (_) => edit(entry),
      onOpenDetails: () => _openDetails(entry),
      onStep: (spots) => step(entry, spots, leaves: false),
      onStart: (spots) => start(entry, spots, leaves: false),
      onUndo: () => _undo(entry),
    );
  }

  void _undo(MediaListEntry entry) =>
      unawaited(attempt(widget.moves.undo(entry.mediaId)));

  Future<void> _import() async {
    if (await AppRoutes.malImport(context) != true || !mounted) return;
    unawaited(_vm.loadLists(both: true, forceRefresh: true));
    unawaited(widget.profileViewModel?.loadProfile(force: true));
    showAppSnackBar(
      context,
      context.l10n.malImportSynced,
      type: AppSnackBarType.success,
    );
  }

  /// The strip under the tabs stays while it tries again.
  Future<void> _retry() async {
    setState(() => _isRetrying = true);
    try {
      await _refresh();
    } finally {
      if (mounted) setState(() => _isRetrying = false);
    }
  }

  /// Only over the whole list being watched, and never beside an offer.
  ListMoment? _moment(List<MediaListEntry> entries) =>
      entries.isNotEmpty &&
          _isWhole &&
          _vm.customList == null &&
          _vm.selectedStatus == MediaListStatus.current &&
          _vm.finishedToOffer.isEmpty
      ? widget.moments.current
      : null;

  /// To the title [moment] is about, or to the list it tells of.
  void _follow(
    BuildContext context,
    ListMoment moment,
    List<MediaListEntry> entries,
  ) {
    widget.moments.markFollowed(moment);
    switch (moment) {
      case NearlyDoneMoment(:final entry) || StoppedMoment(:final entry):
        final index = entries.indexWhere((e) => e.mediaId == entry.mediaId);
        if (index < 0) return;
        unawaited(
          MyListFollow.maybeOf(
            context,
          )?.reveal(ValueKey(entry.mediaId), index / entries.length),
        );
      case AnniversaryMoment(:final entry):
        _openDetails(entry);
      case LastMonthMoment():
        _vm.setSelectedStatus(MediaListStatus.completed);
      case LastTitleMoment():
        _vm.setSelectedStatus(MediaListStatus.planning);
      case RoundNumberMoment():
    }
  }

  List<Widget> _banners(List<MediaListEntry> entries) => [
    MyListTopLine(
      moment: _moment(entries),
      line: _summary(entries),
      builder: (moment) => MyListMoment(
        moment: moment,
        enters: () => widget.moments.enters(moment),
        onTap: (context) => _follow(context, moment, entries),
        onRead: widget.moments.markRead,
        onLeave: widget.moments.leave,
      ),
    ),
    if (_vm.finishedToOffer case final finished when finished.isNotEmpty)
      MyListFinishedRow(
        entries: finished,
        isBusy: _vm.isCompleting,
        onComplete: () => completeFinishedTitles(context, _vm, finished),
        onDismiss: () => _vm.keepWatching(finished),
      ),
  ];

  /// [instead] of what the titles say.
  Widget _summary(List<MediaListEntry> entries, [String? instead]) =>
      MyListSummaryRow(
        summary:
            instead ??
            (entries.isEmpty
                ? null
                : _isWhole
                ? myListSummary(context.l10n, _vm)
                : context.l10n.titlesCount(_vm.matchingEntries.length)),
        filters: listActiveFilters(context.l10n, _vm, _vm.selectedType),
        onClear: _vm.clearFilters,
      );

  void _openDetails(MediaListEntry entry) =>
      AppRoutes.mediaDetail(context, entry.media);
}
