import 'package:anix/domain/models/media.dart';

/// Formats and genres a list is narrowed to: a title must have one of
/// [formats] (when any), every one of [genres] and none of [excludedGenres].
class AttributeFilter {
  const AttributeFilter({
    this.formats = const {},
    this.genres = const {},
    this.excludedGenres = const {},
  });

  static const none = AttributeFilter();

  final Set<String> formats;
  final Set<String> genres;
  final Set<String> excludedGenres;

  bool get isActive =>
      formats.isNotEmpty || genres.isNotEmpty || excludedGenres.isNotEmpty;

  bool matches(Media media) =>
      (formats.isEmpty || formats.contains(media.format)) &&
      genres.every(media.genres.contains) &&
      !excludedGenres.any(media.genres.contains);

  AttributeFilter copyWith({
    Set<String>? formats,
    Set<String>? genres,
    Set<String>? excludedGenres,
  }) {
    return AttributeFilter(
      formats: formats ?? this.formats,
      genres: genres ?? this.genres,
      excludedGenres: excludedGenres ?? this.excludedGenres,
    );
  }
}
