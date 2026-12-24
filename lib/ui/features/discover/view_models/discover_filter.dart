import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/year_range.dart';
import 'package:anix/domain/utils/tag_filter.dart';

/// What Explore searches for; the defaults show its showcase instead.
class DiscoverFilter {
  const DiscoverFilter({
    this.type = MediaType.anime,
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

  final MediaType type;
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

  bool get hasActiveFilters =>
      search.trim().isNotEmpty ||
      genres.isNotEmpty ||
      excludedGenres.isNotEmpty ||
      tags.isActive ||
      formats.isNotEmpty ||
      status != null ||
      season != null ||
      years != null;

  /// Everything narrowed besides the text and the order.
  int get pickCount =>
      genres.length +
      excludedGenres.length +
      tags.count +
      formats.length +
      [status, season, years].nonNulls.length;

  DiscoverFilter copyWith({
    MediaType? type,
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
      type: type ?? this.type,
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
