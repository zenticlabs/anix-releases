import 'dart:async';

import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/views/my_list_filter_sheet.dart';
import 'package:anix/ui/features/my_list/views/widgets/list_active_filters.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_failed.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_follow.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_frame.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_header.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_saved_strip.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_skeleton.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_state.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_summary_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_tabs.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_year_heading.dart';
import 'package:anix/ui/features/profile/view_models/person_list_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/person_list_row.dart';
import 'package:flutter/material.dart';

/// Another person's list, on a page of its own that looks like the viewer's.
class PersonListView extends StatefulWidget {
  const PersonListView({
    super.key,
    required this.viewModel,
    required this.avatarUrl,
    required this.onOpenProfile,
  });

  final PersonListViewModel viewModel;
  final String? avatarUrl;

  /// Goes back to the profile when the page was opened from it.
  final VoidCallback onOpenProfile;

  @override
  State<PersonListView> createState() => _PersonListViewState();
}

class _PersonListViewState extends State<PersonListView> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  bool _isSearching = false;

  PersonListViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    unawaited(_vm.loadUserList(_vm.listType));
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
    null,
  ];

  void _closeSearch() {
    _searchFocus.unfocus();
    _searchController.clear();
    _vm.setFilterQuery('');
    setState(() => _isSearching = false);
  }

  void _clear() {
    _searchController.clear();
    _vm
      ..setFilterQuery('')
      ..clearFilters();
  }

  Future<void> _refresh() => _vm.loadUserList(_vm.listType, force: true);

  /// Runs a change of the viewer's own list.
  Future<void> _change(Future<void> change) async {
    try {
      await change;
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.errorText(e),
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_isSearching,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _closeSearch();
    },
    child: Scaffold(
      backgroundColor: HorizonColors.page,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) => Column(
            children: [
              _header(context),
              _tabs(context),
              if (_isKnown && _error != null)
                MyListSavedStrip(error: _error, onRetry: _refresh),
              Expanded(child: MyListUnderTabs(child: _body(context))),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _header(BuildContext context) => MyListHeader(
    type: _vm.listType,
    onType: _vm.setListType,
    avatarUrl: widget.avatarUrl,
    avatarLabel: '${context.l10n.navProfile}: ${_vm.username}',
    onAvatar: widget.onOpenProfile,
    onBack: () => Navigator.of(context).pop(),
    search: (
      isOpen: _isSearching,
      controller: _searchController,
      focusNode: _searchFocus,
      onChanged: _vm.setFilterQuery,
      onOpen: () {
        setState(() => _isSearching = true);
        _searchFocus.requestFocus();
      },
      onClose: _closeSearch,
    ),
    hasFilters: _vm.hasActiveFilters,
    onFilters: _openFilters,
  );

  void _openFilters() => showMyListFilterSheet(
    context: context,
    list: _vm,
    type: _vm.listType,
    sorts: ListSorts.forOthers,
    scoreLabel: context.l10n.friendScore,
  );

  Widget _tabs(BuildContext context) => MyListTabs(
    selected: _statuses.indexOf(_vm.selectedStatus),
    tabs: [
      for (final status in _statuses)
        (
          label:
              status?.labelFor(context.l10n, _vm.listType) ?? context.l10n.all,
          count: _isKnown ? _vm.countForStatus(status) : null,
          opensMore: false,
        ),
    ],
    onSelect: (index) => _vm.openList(_statuses[index]),
  );

  bool get _isWhole => _vm.filterQuery.isEmpty && !_vm.hasActiveFilters;

  Object? get _error => _vm.listError(_vm.listType);

  /// Whether the titles are here, or it is known that there are none.
  bool get _isKnown =>
      _vm.allEntries.isNotEmpty ||
      !_vm.isLoadingList(_vm.listType) && _error == null;

  Widget _body(BuildContext context) {
    if (!_isKnown) {
      return Padding(
        padding: const EdgeInsets.only(top: MyListUnderTabs.room),
        child: _error == null
            ? const MyListSkeleton()
            : SingleChildScrollView(
                primary: true,
                child: MyListFailed(
                  error: _error!,
                  onRetry: _refresh,
                  isMine: false,
                ),
              ),
      );
    }
    final entries = _vm.filteredEntries;
    final banners = _banners(context, entries);
    final rows = _rows(entries);
    return RefreshIndicator(
      onRefresh: _refresh,
      edgeOffset: MyListUnderTabs.room,
      child: MyListFadeIn(
        // Each list comes up whole, at its own top.
        key: ValueKey((_vm.listType, _vm.selectedStatus)),
        child: MyListFollow(
          list: _vm,
          child: ListView.builder(
            primary: true,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: 24 + MediaQuery.paddingOf(context).bottom,
            ),
            itemCount: banners.length + rows.length,
            itemBuilder: (context, index) => index < banners.length
                ? banners[index]
                : rows[index - banners.length](context),
          ),
        ),
      ),
    );
  }

  List<Widget> _banners(BuildContext context, List<MediaListEntry> entries) => [
    MyListSummaryRow(
      summary: entries.isEmpty ? null : _summary(context, entries.length),
      filters: listActiveFilters(context.l10n, _vm, _vm.listType),
      onClear: _vm.clearFilters,
    ),
    if (entries.isEmpty) _empty(context),
  ];

  String _summary(BuildContext context, int count) => _isWhole && _vm.knowsMine
      ? context.l10n.inCommonWith(_vm.inCommon, _vm.username)
      : context.l10n.titlesCount(count);

  Widget _empty(BuildContext context) {
    final l10n = context.l10n;
    return MyListState(
      pose: SuriPose.searchNoResults,
      title: l10n.emptyList,
      message: _isWhole ? l10n.noTitlesInStatus : l10n.noTitlesMatchFilters,
      actions: [
        if (!_isWhole)
          (label: l10n.clearFilters, icon: null, onTap: _clear, isMain: true),
      ],
    );
  }

  List<WidgetBuilder> _rows(List<MediaListEntry> entries) {
    final rows = <WidgetBuilder>[];
    for (final (i, entry) in entries.indexed) {
      final year = entry.completedAt.year;
      if (_vm.isByYear && (i == 0 || year != entries[i - 1].completedAt.year)) {
        rows.add((_) => MyListYearHeading(year, isFirst: i == 0));
      }
      rows.add((context) => _row(context, entry));
    }
    return rows;
  }

  Widget _row(BuildContext context, MediaListEntry entry) {
    final id = entry.mediaId;
    final place = _vm.placeOf(id);
    return MyListFollow.row(
      key: ValueKey(id),
      child: PersonListRow(
        entry: entry,
        scoreFormat: _vm.scoreFormat,
        place: place,
        onTap: () => AppRoutes.mediaDetail(context, entry.media),
        onAdd: place == null && _vm.knowsMine
            ? () => _change(_vm.addToPlanning(entry.media))
            : null,
        onUndo: _vm.canUndo(id) ? () => _change(_vm.undoAdd(id)) : null,
      ),
    );
  }
}
