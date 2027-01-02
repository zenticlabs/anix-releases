import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/year_range.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/active_filter_row.dart';
import 'package:anix/ui/features/discover/view_models/discover_filter.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_filter_labels.dart';
import 'package:flutter/material.dart';

/// The filters and the order in use over Explore's results; each goes away
/// with a tap.
class DiscoverActiveFilters extends StatelessWidget {
  const DiscoverActiveFilters({
    super.key,
    required this.filter,
    required this.onChanged,
  });

  final DiscoverFilter filter;
  final ValueChanged<DiscoverFilter> onChanged;

  /// Whether there is anything to show for [filter].
  static bool isNeeded(DiscoverFilter filter) =>
      filter.pickCount > 0 || filter.sort != const DiscoverFilter().sort;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ColorScheme(:primary, :secondary) = Theme.of(context).colorScheme;
    List<String> without(List<String> values, String value) => [
      for (final v in values)
        if (v != value) v,
    ];
    ActiveFilter pill(String label, Color color, DiscoverFilter next) =>
        (label: label, color: color, onRemove: () => onChanged(next));
    return ActiveFilterRow(
      onClear: () => onChanged(DiscoverFilter(search: filter.search)),
      filters: [
        if (filter.sort != const DiscoverFilter().sort)
          pill(
            discoverSortLabels(l10n)[filter.sort] ?? filter.sort,
            primary,
            filter.copyWith(sort: const DiscoverFilter().sort),
          ),
        if (filter.type case final type?)
          pill(
            type == MediaType.anime ? l10n.anime : l10n.manga,
            primary,
            filter.copyWith(clearType: true),
          ),
        if (filter.status case final status?)
          pill(
            discoverStatusLabels(l10n)[status] ?? status,
            primary,
            filter.copyWith(clearStatus: true),
          ),
        if (filter.season case final season?)
          pill(season.label(l10n), primary, filter.copyWith(clearSeason: true)),
        if (filter.years case final years?)
          pill(_years(years), primary, filter.copyWith(clearYears: true)),
        for (final format in filter.formats)
          pill(
            mediaFormatLabel(
              l10n,
              format,
              fallbackType: filter.type ?? MediaType.anime,
            ),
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

  static String _years(YearRange years) =>
      years.isSingle ? '${years.from}' : '${years.from}–${years.to}';
}
