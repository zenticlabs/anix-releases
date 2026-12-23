import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/tag_filter.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:anix/ui/core/widgets/filter_sheet_scaffold.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/core/widgets/multi_pick_field.dart';
import 'package:anix/ui/core/widgets/tags_field.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';

/// Filter and sort sheet shared by My List and other users' lists.
Future<void> showMediaListFilterSheet({
  required BuildContext context,
  required MediaType mediaType,
  required ListQuickFilter initialQuickFilter,
  required String? initialFormatFilter,
  required Set<String> initialGenreFilters,
  required Set<String> initialExcludedGenres,
  required TagFilter initialTags,
  required ListSortOption initialSortOption,
  required bool initialSortAscending,
  required List<String> availableFormats,
  required Map<String, int> genreCounts,
  required Future<Map<String, int>> Function() loadTagCounts,
  required int newEpCount,
  String? scoreSortLabel,
  required int Function({
    required ListQuickFilter quickFilter,
    required String? formatFilter,
    required Set<String> genreFilters,
    required Set<String> excludedGenres,
    required TagFilter tags,
  })
  previewCount,
  required void Function({
    required ListQuickFilter quickFilter,
    required String? formatFilter,
    required Set<String> genreFilters,
    required Set<String> excludedGenres,
    required TagFilter tags,
    required ListSortOption sortOption,
    required bool sortAscending,
  })
  onApply,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ListFilterSheet(
      mediaType: mediaType,
      initialQuickFilter: initialQuickFilter,
      initialFormatFilter: initialFormatFilter,
      initialGenreFilters: initialGenreFilters,
      initialExcludedGenres: initialExcludedGenres,
      initialTags: initialTags,
      initialSortOption: initialSortOption,
      initialSortAscending: initialSortAscending,
      availableFormats: availableFormats,
      genreCounts: genreCounts,
      loadTagCounts: loadTagCounts,
      newEpCount: newEpCount,
      scoreSortLabel: scoreSortLabel ?? context.l10n.sortScore,
      previewCount: previewCount,
      onApply: onApply,
    ),
  );
}

class _ListFilterSheet extends StatefulWidget {
  const _ListFilterSheet({
    required this.mediaType,
    required this.initialQuickFilter,
    required this.initialFormatFilter,
    required this.initialGenreFilters,
    required this.initialExcludedGenres,
    required this.initialTags,
    required this.initialSortOption,
    required this.initialSortAscending,
    required this.availableFormats,
    required this.genreCounts,
    required this.loadTagCounts,
    required this.newEpCount,
    required this.scoreSortLabel,
    required this.previewCount,
    required this.onApply,
  });

  final MediaType mediaType;
  final ListQuickFilter initialQuickFilter;
  final String? initialFormatFilter;
  final Set<String> initialGenreFilters;
  final Set<String> initialExcludedGenres;
  final TagFilter initialTags;
  final ListSortOption initialSortOption;
  final bool initialSortAscending;
  final List<String> availableFormats;
  final Map<String, int> genreCounts;
  final Future<Map<String, int>> Function() loadTagCounts;
  final int newEpCount;
  final String scoreSortLabel;
  final int Function({
    required ListQuickFilter quickFilter,
    required String? formatFilter,
    required Set<String> genreFilters,
    required Set<String> excludedGenres,
    required TagFilter tags,
  })
  previewCount;
  final void Function({
    required ListQuickFilter quickFilter,
    required String? formatFilter,
    required Set<String> genreFilters,
    required Set<String> excludedGenres,
    required TagFilter tags,
    required ListSortOption sortOption,
    required bool sortAscending,
  })
  onApply;

  @override
  State<_ListFilterSheet> createState() => _ListFilterSheetState();
}

class _ListFilterSheetState extends State<_ListFilterSheet> {
  late ListQuickFilter _quickFilter;
  late String? _formatFilter;
  late Set<String> _genreFilters;
  late Set<String> _excludedGenres;
  late TagFilter _tags;
  late ListSortOption _sortOption;
  late bool _sortAscending;

  @override
  void initState() {
    super.initState();
    _quickFilter = widget.initialQuickFilter;
    _formatFilter = widget.initialFormatFilter;
    _genreFilters = widget.initialGenreFilters;
    _excludedGenres = widget.initialExcludedGenres;
    _tags = widget.initialTags;
    _sortOption = widget.initialSortOption;
    _sortAscending = widget.initialSortAscending;
  }

  void _clear() {
    setState(() {
      _quickFilter = ListQuickFilter.all;
      _formatFilter = null;
      _genreFilters = const {};
      _excludedGenres = const {};
      _tags = TagFilter.none;
      _sortOption = ListSortOption.updated;
      _sortAscending = false;
    });
  }

  void _apply() {
    widget.onApply(
      quickFilter: _quickFilter,
      formatFilter: _formatFilter,
      genreFilters: _genreFilters,
      excludedGenres: _excludedGenres,
      tags: _tags,
      sortOption: _sortOption,
      sortAscending: _sortAscending,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = widget.availableFormats;
    final genres = widget.genreCounts;
    final newEpCount = widget.newEpCount;
    final previewCount = widget.previewCount(
      quickFilter: _quickFilter,
      formatFilter: _formatFilter,
      genreFilters: _genreFilters,
      excludedGenres: _excludedGenres,
      tags: _tags,
    );
    final hasAnyDraft =
        _quickFilter != ListQuickFilter.all ||
        _formatFilter != null ||
        _genreFilters.isNotEmpty ||
        _excludedGenres.isNotEmpty ||
        _tags.isActive ||
        _sortOption != ListSortOption.updated ||
        _sortAscending;

    final quickOptions = <ListQuickFilter>[
      ListQuickFilter.all,
      if (newEpCount > 0) ListQuickFilter.newEpisodes,
      ListQuickFilter.releasing,
      ListQuickFilter.finished,
      ListQuickFilter.notYetReleased,
      ListQuickFilter.hiatus,
    ];

    return FilterSheetScaffold(
      title: l10n.filters,
      onClear: hasAnyDraft ? _clear : null,
      applyLabel: previewCount == 1
          ? l10n.showOneTitle
          : l10n.showTitlesCount(previewCount),
      onApply: _apply,
      children: [
        LabeledFieldRow(
          left: ChoiceField<ListSortOption>(
            label: l10n.sortBy,
            value: _sortOption,
            options: [
              for (final opt in ListSorts.forOthers)
                (
                  value: opt,
                  label: opt == ListSortOption.score
                      ? widget.scoreSortLabel
                      : opt.label(l10n),
                ),
            ],
            onChanged: (opt) => setState(() {
              if (opt == _sortOption) return;
              _sortOption = opt;
              _sortAscending = ListSorts.startsAscending(opt);
            }),
          ),
          right: ChoiceField<bool>(
            label: l10n.sortOrder,
            value: _sortAscending,
            leading: Icon(
              _sortAscending ? AppIcons.arrowUp : AppIcons.arrowDown,
              size: 17,
              color: Theme.of(context).colorScheme.primary,
            ),
            options: [
              (value: false, label: l10n.descending),
              (value: true, label: l10n.ascending),
            ],
            onChanged: (asc) => setState(() => _sortAscending = asc),
          ),
        ),
        const SizedBox(height: 16),
        LabeledFieldRow(
          left: ChoiceField<ListQuickFilter>(
            label: l10n.status,
            value: _quickFilter,
            options: [
              for (final opt in quickOptions)
                (
                  value: opt,
                  label: opt == ListQuickFilter.newEpisodes
                      ? '${opt.label(l10n)} ($newEpCount)'
                      : opt.label(l10n),
                ),
            ],
            onChanged: (opt) => setState(() => _quickFilter = opt),
          ),
          right: formats.isEmpty
              ? null
              : ChoiceField<String?>(
                  label: l10n.format,
                  value: _formatFilter,
                  options: [
                    (value: null, label: l10n.all),
                    for (final fmt in formats)
                      (
                        value: fmt,
                        label: mediaFormatLabel(
                          l10n,
                          fmt,
                          fallbackType: widget.mediaType,
                        ),
                      ),
                  ],
                  onChanged: (fmt) => setState(() => _formatFilter = fmt),
                ),
        ),
        if (genres.isNotEmpty) ...[
          const SizedBox(height: 16),
          // A title must have every included genre and none left out.
          LabeledFieldRow(
            left: MultiPickField(
              label: l10n.genres,
              options: MultiPickField.byCount({
                for (final genre in {..._genreFilters, ..._excludedGenres})
                  genre: 0,
                ...genres,
              }),
              picks: (included: _genreFilters, excluded: _excludedGenres),
              allowExclude: true,
              searchHint: l10n.searchGenresHint,
              onChanged: (picks) => setState(() {
                _genreFilters = picks.included;
                _excludedGenres = picks.excluded;
              }),
            ),
            right: TagsField(
              load: () async =>
                  MultiPickField.byCount(await widget.loadTagCounts()),
              picks: _tags,
              onChanged: (tags) => setState(() => _tags = tags),
            ),
          ),
        ],
      ],
    );
  }
}
