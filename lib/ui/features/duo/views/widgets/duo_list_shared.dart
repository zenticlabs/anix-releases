import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/attribute_filter.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/active_filter_row.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:anix/ui/core/widgets/filter_sheet_scaffold.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/core/widgets/multi_pick_field.dart';
import 'package:anix/ui/core/widgets/staggered_entrance.dart';
import 'package:anix/ui/core/widgets/tags_field.dart';
import 'package:anix/ui/features/duo/view_models/duo_view_model.dart';
import 'package:flutter/material.dart';

// Shared by the Duo "In Common" and "Exclusive" tabs.

/// Wraps a sliver item builder so its first cards fade in one after another
/// ([StaggeredEntrance]) when a Duo tab is shown at [shownAt].
NullableIndexedWidgetBuilder duoStaggered(
  DateTime shownAt,
  Widget Function(BuildContext context, int index) builder,
) {
  return (context, index) {
    final child = builder(context, index);
    return StaggeredEntrance(
      key: child.key,
      index: index,
      startedAt: shownAt,
      child: child,
    );
  };
}

/// The format, genre and tag filters in use.
Widget buildDuoActiveFilters(
  BuildContext context, {
  required MediaType mediaType,
  required AttributeFilter filter,
  required ValueChanged<AttributeFilter> onChanged,
}) {
  final l10n = context.l10n;
  final ColorScheme(:primary, :secondary) = Theme.of(context).colorScheme;
  Set<String> without(Set<String> values, String value) =>
      {...values}..remove(value);
  ActiveFilter pill(String label, Color color, AttributeFilter next) =>
      (label: label, color: color, onRemove: () => onChanged(next));
  return ActiveFilterRow(
    // The side padding of both tabs.
    pageInset: 16,
    onClear: () => onChanged(AttributeFilter.none),
    filters: [
      for (final format in filter.formats)
        pill(
          mediaFormatLabel(l10n, format, fallbackType: mediaType),
          primary,
          filter.copyWith(formats: without(filter.formats, format)),
        ),
      for (final genre in filter.genres)
        pill(
          genre,
          secondary,
          filter.copyWith(genres: without(filter.genres, genre)),
        ),
      for (final tag in filter.tags.included)
        pill(tag, secondary, filter.copyWith(tags: filter.tags.without(tag))),
      for (final genre in filter.excludedGenres)
        pill(
          l10n.withoutGenre(genre),
          secondary,
          filter.copyWith(
            excludedGenres: without(filter.excludedGenres, genre),
          ),
        ),
      for (final tag in filter.tags.excluded)
        pill(
          l10n.withoutGenre(tag),
          secondary,
          filter.copyWith(tags: filter.tags.without(tag)),
        ),
    ],
  );
}

/// The order of a Duo list for its filter sheet: what there is to pick, by
/// its place in [labels], and what is picked.
typedef DuoSortChoice = ({List<String> labels, int selected, bool ascending});

/// Format, genre and tag filters of a Duo list, below its order; calls [onApplySort] and [onApply] with the choice.
Future<void> showDuoAttributeFilterSheet(
  BuildContext context, {
  required String title,
  required MediaType mediaType,
  required List<String> availableFormats,
  required Map<String, int> genreCounts,
  required Future<Map<String, int>> Function() loadTagCounts,
  required AttributeFilter initial,
  required ValueChanged<AttributeFilter> onApply,
  required DuoSortChoice sort,
  required void Function(int selected, bool ascending) onApplySort,
}) async {
  var draft = initial;
  var draftSort = sort;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        final l10n = ctx.l10n;
        final formatField = availableFormats.isEmpty
            ? null
            : MultiPickField(
                label: l10n.format,
                options: [
                  for (final format in availableFormats)
                    (
                      value: format,
                      label: mediaFormatLabel(
                        l10n,
                        format,
                        fallbackType: mediaType,
                      ),
                      count: null,
                    ),
                ],
                picks: (included: draft.formats, excluded: const {}),
                onChanged: (picks) => setSheetState(
                  () => draft = draft.copyWith(formats: picks.included),
                ),
              );
        final genreField = genreCounts.isEmpty
            ? null
            : MultiPickField(
                label: l10n.genres,
                options: MultiPickField.byCount({
                  for (final genre in {
                    ...draft.genres,
                    ...draft.excludedGenres,
                  })
                    genre: 0,
                  ...genreCounts,
                }),
                picks: (included: draft.genres, excluded: draft.excludedGenres),
                allowExclude: true,
                searchHint: l10n.searchGenresHint,
                onChanged: (picks) => setSheetState(
                  () => draft = draft.copyWith(
                    genres: picks.included,
                    excludedGenres: picks.excluded,
                  ),
                ),
              );
        return FilterSheetScaffold(
          title: title,
          applyLabel: l10n.applyFilters,
          onClear: draft.isActive
              ? () => setSheetState(() => draft = AttributeFilter.none)
              : null,
          onApply: () {
            Navigator.of(ctx).pop();
            if (draftSort != sort) {
              onApplySort(draftSort.selected, draftSort.ascending);
            }
            onApply(draft);
          },
          children: [
            LabeledFieldRow(
              left: ChoiceField<int>(
                label: l10n.sortBy,
                value: draftSort.selected,
                options: [
                  for (final (i, label) in draftSort.labels.indexed)
                    (value: i, label: label),
                ],
                onChanged: (i) => setSheetState(
                  () => draftSort = (
                    labels: draftSort.labels,
                    selected: i,
                    ascending: draftSort.ascending,
                  ),
                ),
              ),
              right: ChoiceField<bool>(
                label: l10n.sortOrder,
                value: draftSort.ascending,
                options: [
                  (value: false, label: l10n.descending),
                  (value: true, label: l10n.ascending),
                ],
                onChanged: (ascending) => setSheetState(
                  () => draftSort = (
                    labels: draftSort.labels,
                    selected: draftSort.selected,
                    ascending: ascending,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (formatField == null && genreField == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  l10n.duoNoFiltersAvailable,
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
              )
            else if (formatField != null && genreField != null)
              LabeledFieldRow(left: formatField, right: genreField)
            else
              ?formatField ?? genreField,
            if (formatField != null || genreField != null) ...[
              const SizedBox(height: 16),
              TagsField(
                load: () async => MultiPickField.byCount(await loadTagCounts()),
                picks: draft.tags,
                onChanged: (tags) =>
                    setSheetState(() => draft = draft.copyWith(tags: tags)),
              ),
            ],
          ],
        );
      },
    ),
  );
}

extension DuoSharedFilterLabel on DuoSharedFilter {
  String label(AppLocalizations l10n) => switch (this) {
    DuoSharedFilter.all => l10n.filterAll,
    DuoSharedFilter.bothWatching => l10n.duoFilterBothWatching,
    DuoSharedFilter.bothCompleted => l10n.duoFilterBothCompleted,
  };
}

extension DuoSharedSortLabel on DuoSharedSort {
  String label(AppLocalizations l10n) => switch (this) {
    DuoSharedSort.agreement => l10n.duoSortAgreement,
    DuoSharedSort.disagreement => l10n.duoSortDisagreement,
    DuoSharedSort.myScore => l10n.sortYourScore,
    DuoSharedSort.friendScore => l10n.duoSortFriendScore,
    DuoSharedSort.title => l10n.sortTitle,
  };
}

extension DuoExclusiveFilterLabel on DuoExclusiveFilter {
  String label(AppLocalizations l10n) => switch (this) {
    DuoExclusiveFilter.all => l10n.filterAll,
    DuoExclusiveFilter.completed => l10n.duoFilterCompleted,
    DuoExclusiveFilter.highScore => l10n.duoFilterHighScore,
    DuoExclusiveFilter.current => l10n.duoFilterCurrent,
  };
}

extension DuoExclusiveSortLabel on DuoExclusiveSort {
  String label(AppLocalizations l10n) => switch (this) {
    DuoExclusiveSort.score => l10n.duoSortTopScore,
    DuoExclusiveSort.communityScore => l10n.sortAniListScore,
    DuoExclusiveSort.updated => l10n.sortUpdated,
    DuoExclusiveSort.title => l10n.sortTitle,
  };
}
