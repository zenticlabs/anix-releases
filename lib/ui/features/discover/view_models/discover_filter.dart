import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/year_range.dart';
import 'package:anix/domain/utils/tag_filter.dart';

/// What Explore searches for; the defaults show its showcase instead.
class DiscoverFilter {
  const DiscoverFilter({
    this.type,
    this.search = '',
    this.genres = const [],
    this.excludedGenres = const [],
    this.tags = TagFilter.none,
    this.formats = const [],
    this.status,
    this.season,
    this.years,
    this.sort = 'TRENDING_DESC',
  });

  /// Null for both anime and manga.
  final MediaType? type;
  final String search;
  final List<String> genres;
  final List<String> excludedGenres;
  final TagFilter tags;
  final List<String> formats;
  final String? status;
  final MediaSeason? season;

  /// Start years searched, one or a range; null for any.
  final YearRange? years;
  final String sort;

  /// Whether there is something to search for.
  bool get isSearch =>
      search.trim().isNotEmpty || pickCount > 0 || sort != 'TRENDING_DESC';

  /// Everything narrowed besides the text and the order.
  int get pickCount =>
      genres.length +
      excludedGenres.length +
      tags.count +
      formats.length +
      [type, status, season, years].nonNulls.length;

  DiscoverFilter copyWith({
    MediaType? type,
    bool clearType = false,
    String? search,
    List<String>? genres,
    List<String>? excludedGenres,
    TagFilter? tags,
    List<String>? formats,
    String? status,
    bool clearStatus = false,
    MediaSeason? season,
    bool clearSeason = false,
    YearRange? years,
    bool clearYears = false,
    String? sort,
  }) {
    return DiscoverFilter(
      type: clearType ? null : (type ?? this.type),
      search: search ?? this.search,
      genres: genres ?? this.genres,
      excludedGenres: excludedGenres ?? this.excludedGenres,
      tags: tags ?? this.tags,
      formats: formats ?? this.formats,
      status: clearStatus ? null : (status ?? this.status),
      season: clearSeason ? null : (season ?? this.season),
      years: clearYears ? null : (years ?? this.years),
      sort: sort ?? this.sort,
    );
  }
}
