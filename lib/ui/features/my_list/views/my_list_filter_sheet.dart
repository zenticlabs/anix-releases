import 'package:anix/domain/utils/tag_filter.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:anix/ui/core/widgets/filter_sheet_scaffold.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/core/widgets/multi_pick_field.dart';
import 'package:anix/ui/core/widgets/tags_field.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';

/// My List's filters as two-column fields: layout and status, format and
/// genres, then tags (their own sheets: wanted or left out). The sort lives at the
/// search field's end. Nothing changes until the apply button.
Future<void> showMyListFilterSheet({
  required BuildContext context,
  required MyListViewModel viewModel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _FilterSheet(viewModel: viewModel),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.viewModel});

  final MyListViewModel viewModel;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late final _vm = widget.viewModel;
  late var _viewMode = _vm.viewMode;
  late var _quickFilter = _vm.quickFilter;
  late var _formatFilter = _vm.formatFilter;
  late var _genres = _vm.genreFilters;
  late var _excluded = _vm.excludedGenres;
  late var _tags = _vm.tagFilter;

  bool get _changed =>
      _quickFilter != ListQuickFilter.all ||
      _formatFilter != null ||
      _genres.isNotEmpty ||
      _excluded.isNotEmpty ||
      _tags.isActive;

  void _clear() => setState(() {
    _quickFilter = ListQuickFilter.all;
    _formatFilter = null;
    _genres = const {};
    _excluded = const {};
    _tags = TagFilter.none;
  });

  void _apply() {
    _vm
      ..setViewMode(_viewMode)
      ..applyFilters(
        quickFilter: _quickFilter,
        formatFilter: _formatFilter,
        genreFilters: _genres,
        excludedGenres: _excluded,
        tags: _tags,
      );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = _vm.previewFilterCount(
      quickFilter: _quickFilter,
      formatFilter: _formatFilter,
      genreFilters: _genres,
      excludedGenres: _excluded,
      tags: _tags,
    );
    return FilterSheetScaffold(
      title: l10n.filters,
      onClear: _changed ? _clear : null,
      applyLabel: count == 1 ? l10n.showOneTitle : l10n.showTitlesCount(count),
      onApply: _apply,
      children: [
        LabeledFieldRow(
          left: _layoutField(context),
          right: _statusField(context),
        ),
        const SizedBox(height: 16),
        LabeledFieldRow(
          left: _vm.availableFormats.isEmpty
              ? _genresField(context)
              : _formatField(context),
          right: _vm.availableFormats.isEmpty ? null : _genresField(context),
        ),
        const SizedBox(height: 16),
        TagsField(
          load: () async => MultiPickField.byCount(await _vm.loadTagCounts()),
          picks: _tags,
          onChanged: (tags) => setState(() => _tags = tags),
        ),
      ],
    );
  }

  Widget _layoutField(BuildContext context) {
    final l10n = context.l10n;
    return ChoiceField<ListViewMode>(
      label: l10n.viewModeSection,
      value: _viewMode,
      leading: Icon(
        _viewMode == ListViewMode.list ? AppIcons.viewCards : AppIcons.viewGrid,
        size: 17,
        color: AppTheme.textSecondary,
      ),
      options: [
        for (final mode in ListViewMode.values)
          (value: mode, label: mode.label(l10n)),
      ],
      onChanged: (mode) => setState(() => _viewMode = mode),
    );
  }

  Widget _statusField(BuildContext context) {
    final l10n = context.l10n;
    final newEpCount = _vm.newEpisodesCountInStatus;
    return ChoiceField<ListQuickFilter>(
      label: l10n.status,
      value: _quickFilter,
      options: [
        for (final option in ListQuickFilter.values)
          if (option != ListQuickFilter.newEpisodes || newEpCount > 0)
            (
              value: option,
              label: option == ListQuickFilter.newEpisodes
                  ? '${option.label(l10n)} ($newEpCount)'
                  : option.label(l10n),
            ),
      ],
      onChanged: (option) => setState(() => _quickFilter = option),
    );
  }

  Widget _formatField(BuildContext context) {
    final l10n = context.l10n;
    return ChoiceField<String?>(
      label: l10n.format,
      value: _formatFilter,
      options: [
        (value: null, label: l10n.all),
        for (final format in _vm.availableFormats)
          (
            value: format,
            label: mediaFormatLabel(
              l10n,
              format,
              fallbackType: _vm.selectedType,
            ),
          ),
      ],
      onChanged: (format) => setState(() => _formatFilter = format),
    );
  }

  Widget _genresField(BuildContext context) {
    return MultiPickField(
      label: context.l10n.genres,
      options: MultiPickField.byCount({
        for (final genre in {..._genres, ..._excluded}) genre: 0,
        ..._vm.genreCounts,
      }),
      picks: (included: _genres, excluded: _excluded),
      allowExclude: true,
      searchHint: context.l10n.searchGenresHint,
      onChanged: (picks) => setState(() {
        _genres = picks.included;
        _excluded = picks.excluded;
      }),
    );
  }
}
