import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/utils/list_filtering.dart';
import 'package:anix/ui/core/widgets/active_filter_row.dart';

/// The filters in use over [list], My List or another person's, each with its
/// way out: blue what is wanted, orange what is left out.
List<ActiveFilter> listActiveFilters(
  AppLocalizations l10n,
  ListFiltering list,
  MediaType type,
) {
  const wanted = HorizonColors.accent;
  const excluded = HorizonColors.finish;
  final nameOut = l10n.pickedOut;
  return [
    if (list.quickFilter != ListQuickFilter.all)
      (
        label: list.quickFilter.label(l10n),
        color: wanted,
        onRemove: () => list.setQuickFilter(ListQuickFilter.all),
      ),
    if (list.formatFilter case final format?)
      (
        label: mediaFormatLabel(l10n, format, fallbackType: type),
        color: wanted,
        onRemove: list.clearFormatFilter,
      ),
    for (final genre in list.genreFilters)
      (
        label: genre,
        color: wanted,
        onRemove: () => list.removeGenreFilter(genre),
      ),
    for (final tag in list.tagFilter.included)
      (label: tag, color: wanted, onRemove: () => list.removeTag(tag)),
    for (final genre in list.excludedGenres)
      (
        label: nameOut(genre),
        color: excluded,
        onRemove: () => list.removeExcludedGenre(genre),
      ),
    for (final tag in list.tagFilter.excluded)
      (
        label: nameOut(tag),
        color: excluded,
        onRemove: () => list.removeTag(tag),
      ),
  ];
}
