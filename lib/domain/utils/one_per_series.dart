import 'package:anix/domain/models/media.dart';

/// What a title adds to the name of its series: "Season 2", "3rd Season",
/// "II", "The Movie", or anything after a colon.
final RegExp _addition = RegExp(
  r'(: .*|[\s:–-]+(season|part|cour)\s*\d.*|\s+\d+(st|nd|rd|th)\s+(season|part|cour).*'
  r'|\s+(ii|iii|iv|v|vi|vii|viii)(\s.*)?|\s+[2-9]|\s+(the\s+)?movie.*)$',
);

String _seriesName(Media media) =>
    media.title.userPreferred.toLowerCase().trim().replaceFirst(_addition, '');

/// [items] with only the first title of each series, told by their names:
/// lists of suggestions don't bring how titles are related. None of the
/// series of [except].
List<Media> onePerSeries(Iterable<Media> items, {Media? except}) {
  final seen = {if (except != null) _seriesName(except)};
  return [
    for (final media in items)
      if (media.id != except?.id && seen.add(_seriesName(media))) media,
  ];
}
