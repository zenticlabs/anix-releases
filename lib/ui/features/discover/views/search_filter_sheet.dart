import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/year_range.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:anix/ui/core/widgets/filter_sheet_scaffold.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/core/widgets/multi_pick_field.dart';
import 'package:anix/ui/core/widgets/tags_field.dart';
import 'package:anix/ui/core/widgets/year_range_field.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_filter_labels.dart';
import 'package:flutter/material.dart';

class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({
    super.key,
    required this.initialFilter,
    required this.loadTags,
    required this.onApply,
    this.resetFilter,
  });

  final DiscoverFilter initialFilter;

  /// The names of the tags to pick from.
  final Future<List<String>> Function() loadTags;

  /// What "Clear" goes back to (the search text is kept); by default no
  /// filters and the trending order.
  final DiscoverFilter? resetFilter;
  final ValueChanged<DiscoverFilter> onApply;

  @override
  State<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet> {
  static const _genres = [
    'Action',
    'Adventure',
    'Comedy',
    'Drama',
    'Ecchi',
    'Fantasy',
    'Horror',
    'Mahou Shoujo',
    'Mecha',
    'Music',
    'Mystery',
    'Psychological',
    'Romance',
    'Sci-Fi',
    'Slice of Life',
    'Sports',
    'Supernatural',
    'Thriller',
  ];

  static const _animeFormats = ['TV', 'MOVIE', 'OVA', 'ONA', 'SPECIAL'];
  static const _mangaFormats = ['MANGA', 'NOVEL', 'ONE_SHOT'];

  static List<String> _formatsOf(MediaType? type) => [
    if (type != MediaType.manga) ..._animeFormats,
    if (type != MediaType.anime) ..._mangaFormats,
  ];

  late DiscoverFilter _draft;

  /// Leaves out the formats, and the season, that [type] doesn't have.
  void _setType(MediaType? type) => setState(
    () => _draft = _draft.copyWith(
      type: type,
      clearType: type == null,
      formats: _draft.formats.where(_formatsOf(type).contains).toList(),
      clearSeason: type == MediaType.manga,
    ),
  );

  @override
  void initState() {
    super.initState();
    _draft = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = _formatsOf(_draft.type);
    final yearField = YearRangeField(
      label: l10n.year,
      value: _draft.years,
      min: YearRange.firstYear(_draft.type),
      max: YearRange.lastYear(DateTime.now()),
      onChanged: (years) => setState(
        () => _draft = years == null
            ? _draft.copyWith(clearYears: true)
            : _draft.copyWith(years: years),
      ),
    );

    final formatField = MultiPickField(
      label: l10n.format,
      options: [
        for (final fmt in formats)
          (
            value: fmt,
            label: mediaFormatLabel(
              l10n,
              fmt,
              fallbackType: _draft.type ?? MediaType.anime,
            ),
            count: null,
          ),
      ],
      picks: (included: _draft.formats.toSet(), excluded: const {}),
      onChanged: (picks) => setState(
        () => _draft = _draft.copyWith(formats: picks.included.toList()),
      ),
    );
    final genresField = MultiPickField(
      label: l10n.genres,
      options: [
        for (final genre in _genres) (value: genre, label: genre, count: null),
      ],
      picks: (
        included: _draft.genres.toSet(),
        excluded: _draft.excludedGenres.toSet(),
      ),
      allowExclude: true,
      searchHint: l10n.searchGenresHint,
      onChanged: (picks) => setState(
        () => _draft = _draft.copyWith(
          genres: picks.included.toList(),
          excludedGenres: picks.excluded.toList(),
        ),
      ),
    );
    final tagsField = TagsField(
      load: () async => [
        for (final tag in await widget.loadTags())
          (value: tag, label: tag, count: null),
      ],
      picks: _draft.tags,
      onChanged: (tags) => setState(() => _draft = _draft.copyWith(tags: tags)),
    );

    return FilterSheetScaffold(
      title: l10n.sortAndFilter,
      onClear: _draft.isSearch
          ? () => setState(() {
              _draft = (widget.resetFilter ?? const DiscoverFilter()).copyWith(
                search: _draft.search,
              );
            })
          : null,
      applyLabel: l10n.applyFiltersTitle,
      onApply: () {
        Navigator.of(context).pop();
        widget.onApply(_draft);
      },
      children: [
        ChoiceField<MediaType?>(
          label: l10n.mediaType,
          value: _draft.type,
          options: [
            (value: null, label: l10n.all),
            (value: MediaType.anime, label: l10n.anime),
            (value: MediaType.manga, label: l10n.manga),
          ],
          onChanged: _setType,
        ),
        const SizedBox(height: 16),
        LabeledFieldRow(
          left: ChoiceField<String>(
            label: l10n.sortBy,
            value: _draft.sort,
            options: [
              for (final e in discoverSortLabels(l10n).entries)
                (value: e.key, label: e.value),
            ],
            onChanged: (sort) =>
                setState(() => _draft = _draft.copyWith(sort: sort)),
          ),
          right: ChoiceField<String?>(
            label: l10n.status,
            value: _draft.status,
            options: [
              (value: null, label: l10n.all),
              for (final e in discoverStatusLabels(l10n).entries)
                (value: e.key, label: e.value),
            ],
            onChanged: (status) => setState(
              () => _draft = status == null
                  ? _draft.copyWith(clearStatus: true)
                  : _draft.copyWith(status: status),
            ),
          ),
        ),
        if (_draft.type != MediaType.manga) ...[
          const SizedBox(height: 16),
          LabeledFieldRow(
            left: ChoiceField<MediaSeason?>(
              label: l10n.season,
              value: _draft.season,
              options: [
                (value: null, label: l10n.anySeason),
                for (final season in MediaSeason.values)
                  (value: season, label: season.label(l10n)),
              ],
              onChanged: (season) => setState(
                () => _draft = season == null
                    ? _draft.copyWith(clearSeason: true)
                    : _draft.copyWith(season: season),
              ),
            ),
            right: yearField,
          ),
          const SizedBox(height: 16),
          LabeledFieldRow(left: formatField, right: genresField),
          const SizedBox(height: 16),
          tagsField,
        ] else ...[
          const SizedBox(height: 16),
          LabeledFieldRow(left: yearField, right: formatField),
          const SizedBox(height: 16),
          LabeledFieldRow(left: genresField, right: tagsField),
        ],
      ],
    );
  }
}
