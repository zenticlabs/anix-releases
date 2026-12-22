import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/attribute_filter.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/filter_sheet_scaffold.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/core/widgets/multi_pick_field.dart';
import 'package:anix/ui/core/widgets/staggered_entrance.dart';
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

/// Removable chips for the active format/genre filters.
Widget buildDuoActiveFilterChips(
  BuildContext context, {
  required MediaType mediaType,
  required AttributeFilter filter,
  required ValueChanged<AttributeFilter> onChanged,
}) {
  final l10n = context.l10n;
  return Wrap(
    spacing: 8,
    runSpacing: 6,
    children: [
      for (final format in filter.formats)
        InputChip(
          label: Text(mediaFormatLabel(l10n, format, fallbackType: mediaType)),
          onDeleted: () => onChanged(
            filter.copyWith(formats: {...filter.formats}..remove(format)),
          ),
        ),
      for (final genre in filter.genres)
        InputChip(
          label: Text(genre),
          onDeleted: () => onChanged(
            filter.copyWith(genres: {...filter.genres}..remove(genre)),
          ),
        ),
      for (final genre in filter.excludedGenres)
        InputChip(
          label: Text(l10n.withoutGenre(genre)),
          onDeleted: () => onChanged(
            filter.copyWith(
              excludedGenres: {...filter.excludedGenres}..remove(genre),
            ),
          ),
        ),
    ],
  );
}

/// Format/genre filters of a Duo list; calls [onApply] with the choice.
Future<void> showDuoAttributeFilterSheet(
  BuildContext context, {
  required String title,
  required MediaType mediaType,
  required List<String> availableFormats,
  required Map<String, int> genreCounts,
  required AttributeFilter initial,
  required ValueChanged<AttributeFilter> onApply,
}) async {
  var draft = initial;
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
            onApply(draft);
          },
          children: [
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
          ],
        );
      },
    ),
  );
}

/// The "sort by" trigger of a Duo list.
class DuoSortTriggerPill extends StatelessWidget {
  const DuoSortTriggerPill({
    super.key,
    required this.label,
    required this.ascending,
    required this.accent,
  });

  final String label;
  final bool ascending;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ascending ? AppIcons.arrowUp : AppIcons.arrowDown,
            size: 14,
            color: accent,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(width: 2),
          const Icon(
            AppIcons.chevronDown,
            size: 16,
            color: AppTheme.textSecondary,
          ),
        ],
      ),
    );
  }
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
