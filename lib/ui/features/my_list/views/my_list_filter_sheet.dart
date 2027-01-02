import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/tag_filter.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/utils/list_filtering.dart';
import 'package:anix/ui/core/widgets/multi_pick_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_filter_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_filter_picks.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_layout_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_pick_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_sheet_frame.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_sort_field.dart';
import 'package:flutter/material.dart';

/// The order and the filters of the list, the viewer's or another
/// person's ([scoreLabel] says whose score it is). The [list] behind follows
/// each choice at once; what a field offers opens in the same sheet.
Future<void> showMyListFilterSheet({
  required BuildContext context,
  required ListFiltering list,
  required MediaType type,
  required List<ListSortOption> sorts,
  String? scoreLabel,
  bool hasLayouts = false,
}) => showMyListSheet<void>(
  context,
  (_) => _FilterSheet(
    list: list,
    type: type,
    sorts: sorts,
    scoreLabel: scoreLabel,
    hasLayouts: hasLayouts,
  ),
);

enum _Page { fields, sort, status, format, genres, tags }

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.list,
    required this.type,
    required this.sorts,
    this.scoreLabel,
    required this.hasLayouts,
  });

  final ListFiltering list;
  final MediaType type;
  final List<ListSortOption> sorts;
  final String? scoreLabel;

  /// Whether the list can also be shown in other layouts.
  final bool hasLayouts;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  ListFiltering get _list => widget.list;

  _Page _page = _Page.fields;

  /// Asked for when their page first opens, not with the sheet.
  Map<String, int>? _tagCounts;
  Object? _tagsError;

  /// Of the pages that scroll; the others are as tall as what they hold.
  static const double _scrollingHeight = 340;
  static const double _margin = MyListSheetFrame.margin;
  static const double _gap = 8;

  void _open(_Page page) {
    setState(() => _page = page);
    if (page == _Page.tags && _tagCounts == null) unawaited(_loadTags());
  }

  void _back() => _open(_Page.fields);

  Future<void> _loadTags() async {
    setState(() => _tagsError = null);
    try {
      final counts = await _list.loadTagCounts();
      if (mounted) setState(() => _tagCounts = counts);
    } catch (e) {
      if (mounted) setState(() => _tagsError = e);
    }
  }

  void _filter({
    ListQuickFilter? status,
    (String?,)? format,
    MultiPicks? genres,
    TagFilter? tags,
  }) => _list.applyFilters(
    quickFilter: status ?? _list.quickFilter,
    formatFilter: format == null ? _list.formatFilter : format.$1,
    genreFilters: genres?.included ?? _list.genreFilters,
    excludedGenres: genres?.excluded ?? _list.excludedGenres,
    tags: tags ?? _list.tagFilter,
  );

  static const MultiPicks _none = (included: {}, excluded: {});

  MultiPicks get _genres =>
      (included: _list.genreFilters, excluded: _list.excludedGenres);

  MultiPicks get _tags =>
      (included: _list.tagFilter.included, excluded: _list.tagFilter.excluded);

  /// Takes out what [page] picks; on the fields' own, everything.
  VoidCallback? _clearOf(_Page page) => switch (page) {
    _Page.fields => _list.hasActiveFilters ? _list.clearFilters : null,
    _Page.sort => null,
    _Page.status =>
      _list.quickFilter == ListQuickFilter.all
          ? null
          : () => _filter(status: ListQuickFilter.all),
    _Page.format =>
      _list.formatFilter == null ? null : () => _filter(format: (null,)),
    _Page.genres => _genres.isEmpty ? null : () => _filter(genres: _none),
    _Page.tags => _tags.isEmpty ? null : () => _filter(tags: TagFilter.none),
  };

  String _titleOf(_Page page) => switch (page) {
    _Page.fields => context.l10n.sortAndFilter,
    _Page.sort => context.l10n.sortBy,
    _Page.status => context.l10n.status,
    _Page.format => context.l10n.format,
    _Page.genres => context.l10n.genres,
    _Page.tags => context.l10n.mediaTags,
  };

  String _sortLabel(ListSortOption option) =>
      (option == ListSortOption.score ? widget.scoreLabel : null) ??
      option.shortLabel(context.l10n);

  String _formatLabel(String format) =>
      mediaFormatLabel(context.l10n, format, fallbackType: widget.type);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _list,
    builder: (context, _) {
      final clear = _clearOf(_page);
      return MyListSheetFrame(
        page: _page,
        title: _titleOf(_page),
        onBack: _page == _Page.fields ? null : _back,
        action: clear == null
            ? null
            : TextButton(
                onPressed: clear,
                style: TextButton.styleFrom(
                  foregroundColor: HorizonColors.accent,
                ),
                child: Text(context.l10n.clear),
              ),
        // A pick there already goes back.
        footer: _page == _Page.sort ? null : _show(context),
        child: switch (_page) {
          _Page.fields => _fields(context),
          _Page.sort => _sorts(),
          _Page.status => _statuses(context),
          _Page.format => _formats(context),
          _Page.genres => _scrolling(_genrePicks(context)),
          _Page.tags => _scrolling(_tagPicks(context)),
        },
      );
    },
  );

  Widget _show(BuildContext context) {
    final l10n = context.l10n;
    final count = _list.matchingEntries.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(_margin, 8, _margin, 20),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          style: FilledButton.styleFrom(
            backgroundColor: HorizonColors.accent,
            foregroundColor: HorizonColors.page,
            minimumSize: const Size.fromHeight(54),
            shape: const StadiumBorder(),
          ),
          child: Text(
            count == 0 ? l10n.noResults : l10n.showTitlesCount(count),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  Widget _fields(BuildContext context) {
    final l10n = context.l10n;
    final formats = _list.availableFormats;
    final hasFormats = formats.length > 1 || _list.formatFilter != null;
    final hasGenres = _list.genreCounts.isNotEmpty || !_genres.isEmpty;
    Widget field(_Page page, String value, {bool hasChoice = true}) =>
        MyListFilterField(
          label: _titleOf(page),
          value: value,
          onOpen: hasChoice ? () => _open(page) : null,
          onClear: _clearOf(page),
        );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(_margin, 4, _margin, 8),
      child: Column(
        children: [
          MyListSortField(
            option: _list.sortOption,
            label: _sortLabel(_list.sortOption),
            isAscending: _list.sortAscending,
            onOpen: () => _open(_Page.sort),
            onTurn: () => _list.setSortOption(_list.sortOption),
          ),
          const SizedBox(height: _gap),
          _pair(
            field(_Page.status, _list.quickFilter.label(l10n)),
            field(_Page.format, switch (_list.formatFilter ??
                (hasFormats ? null : formats.firstOrNull)) {
              final format? => _formatLabel(format),
              null => l10n.all,
            }, hasChoice: hasFormats),
          ),
          const SizedBox(height: _gap),
          _pair(
            _picksField(_Page.genres, _genres, hasChoice: hasGenres),
            _picksField(_Page.tags, _tags),
          ),
          if (widget.hasLayouts) ...[
            const SizedBox(height: _gap),
            MyListLayoutField(
              layout: _list.viewMode,
              onPick: _list.setViewMode,
            ),
          ],
        ],
      ),
    );
  }

  Widget _pair(Widget left, Widget right) => Row(
    children: [
      Expanded(child: left),
      const SizedBox(width: _gap),
      Expanded(child: right),
    ],
  );

  /// A field with several picks: the first, and how many more there are.
  Widget _picksField(_Page page, MultiPicks picks, {bool hasChoice = true}) {
    final l10n = context.l10n;
    final names = [
      ...picks.included,
      for (final value in picks.excluded) l10n.pickedOut(value),
    ];
    return MyListFilterField(
      label: _titleOf(page),
      value: names.firstOrNull ?? l10n.all,
      more: names.length - 1,
      onOpen: hasChoice ? () => _open(page) : null,
      onClear: _clearOf(page),
      isExclusion: picks.included.isEmpty && picks.excluded.isNotEmpty,
    );
  }

  Widget _rows(List<Widget> rows) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(_margin, 0, _margin, 8),
    child: Column(children: rows),
  );

  Widget _sorts() => _rows([
    for (final option in widget.sorts)
      MyListPickRow.only(
        label: _sortLabel(option),
        icon: listSortIcon(option),
        isPicked: option == _list.sortOption,
        onTap: () {
          if (option != _list.sortOption) _list.setSortOption(option);
          _back();
        },
      ),
  ]);

  /// One of a page where only one can be picked, which then closes. What would
  /// leave no title can't be.
  Widget _single({
    required String label,
    required bool isPicked,
    required int count,
    required VoidCallback onPick,
  }) => MyListPickRow.only(
    label: label,
    count: count,
    isPicked: isPicked,
    onTap: count == 0 && !isPicked
        ? null
        : () {
            onPick();
            _back();
          },
  );

  int _countWith({ListQuickFilter? status, (String?,)? format}) =>
      _list.previewFilterCount(
        quickFilter: status ?? _list.quickFilter,
        formatFilter: format == null ? _list.formatFilter : format.$1,
        genreFilters: _list.genreFilters,
        excludedGenres: _list.excludedGenres,
        tags: _list.tagFilter,
      );

  Widget _statuses(BuildContext context) => _rows([
    for (final status in ListQuickFilter.values)
      _single(
        label: status.label(context.l10n),
        isPicked: status == _list.quickFilter,
        count: _countWith(status: status),
        onPick: () => _filter(status: status),
      ),
  ]);

  Widget _formats(BuildContext context) => _rows([
    for (final format in [null, ..._list.availableFormats])
      _single(
        label: format == null ? context.l10n.all : _formatLabel(format),
        isPicked: format == _list.formatFilter,
        count: _countWith(format: (format,)),
        onPick: () => _filter(format: (format,)),
      ),
  ]);

  /// A page with a list of its own, as tall whatever it shows.
  Widget _scrolling(Widget child) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(_scrollingHeight),
    child: child,
  );

  Widget _genrePicks(BuildContext context) => MyListFilterPicks(
    options: MultiPickField.byCount({
      for (final genre in _genres.all) genre: 0,
      ..._list.genreCounts,
    }),
    picks: _genres,
    searchHint: context.l10n.searchGenresHint,
    onChanged: (picks) => _filter(genres: picks),
  );

  Widget _tagPicks(BuildContext context) {
    final l10n = context.l10n;
    if (_tagsError case final error?) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                l10n.errorText(error),
                textAlign: TextAlign.center,
                style: const TextStyle(color: HorizonColors.textSoft),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: _loadTags, child: Text(l10n.tryAgain)),
            ],
          ),
        ),
      );
    }
    final counts = _tagCounts;
    if (counts == null) {
      return Center(
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          semanticsLabel: l10n.loadingTags,
        ),
      );
    }
    return MyListFilterPicks(
      options: MultiPickField.byCount({
        for (final tag in _tags.all) tag: 0,
        ...counts,
      }),
      picks: _tags,
      searchHint: l10n.searchTagsHint,
      onChanged: (picks) => _filter(
        tags: TagFilter(included: picks.included, excluded: picks.excluded),
      ),
    );
  }
}
