import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/tag_filter.dart';

/// Formats, genres and tags a list is narrowed to: a title must have one of
/// [formats] (when any), every one of [genres], none of [excludedGenres] and fit [tags].
class AttributeFilter {
  const AttributeFilter({
    this.formats = const {},
    this.genres = const {},
    this.excludedGenres = const {},
    this.tags = TagFilter.none,
  });

  static const none = AttributeFilter();

  final Set<String> formats;
  final Set<String> genres;
  final Set<String> excludedGenres;
  final TagFilter tags;

  bool get isActive =>
      formats.isNotEmpty ||
      genres.isNotEmpty ||
      excludedGenres.isNotEmpty ||
      tags.isActive;

  int get count =>
      formats.length + genres.length + excludedGenres.length + tags.count;

  /// [mediaTags] are read apart from [media], see `listTagsQuery`.
  bool matches(Media media, {Set<String> mediaTags = const {}}) =>
      (formats.isEmpty || formats.contains(media.format)) &&
      genres.every(media.genres.contains) &&
      !excludedGenres.any(media.genres.contains) &&
      tags.matches(mediaTags);

  AttributeFilter copyWith({
    Set<String>? formats,
    Set<String>? genres,
    Set<String>? excludedGenres,
    TagFilter? tags,
  }) {
    return AttributeFilter(
      formats: formats ?? this.formats,
      genres: genres ?? this.genres,
      excludedGenres: excludedGenres ?? this.excludedGenres,
      tags: tags ?? this.tags,
    );
  }
}
