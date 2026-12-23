import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/utils/list_filtering.dart';
import 'package:anix/ui/core/widgets/active_filter_row.dart';
import 'package:flutter/material.dart';

/// The filters in use over My List or another person's list.
class ListActiveFilters extends StatelessWidget {
  const ListActiveFilters({
    super.key,
    required this.list,
    required this.type,
    this.pageInset = 0,
  });

  final ListFiltering list;
  final MediaType type;

  /// See [ActiveFilterRow.pageInset].
  final double pageInset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ColorScheme(:primary, :secondary) = Theme.of(context).colorScheme;
    return ActiveFilterRow(
      pageInset: pageInset,
      onClear: list.clearFilters,
      filters: [
        if (list.quickFilter != ListQuickFilter.all)
          (
            label: list.quickFilter.label(l10n),
            color: primary,
            onRemove: () => list.setQuickFilter(ListQuickFilter.all),
          ),
        if (list.formatFilter case final format?)
          (
            label: mediaFormatLabel(l10n, format, fallbackType: type),
            color: primary,
            onRemove: list.clearFormatFilter,
          ),
        for (final genre in list.genreFilters)
          (
            label: genre,
            color: secondary,
            onRemove: () => list.removeGenreFilter(genre),
          ),
        for (final tag in list.tagFilter.included)
          (label: tag, color: secondary, onRemove: () => list.removeTag(tag)),
        for (final genre in list.excludedGenres)
          (
            label: l10n.withoutGenre(genre),
            color: secondary,
            onRemove: () => list.removeExcludedGenre(genre),
          ),
        for (final tag in list.tagFilter.excluded)
          (
            label: l10n.withoutGenre(tag),
            color: secondary,
            onRemove: () => list.removeTag(tag),
          ),
      ],
    );
  }
}
