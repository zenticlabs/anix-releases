import 'package:anix/domain/models/media.dart';

/// Which season of a series a title is, and which part of that season.
typedef SeasonNumber = ({int season, int? part});

/// Reads the season a title says it is. AniList has no field for it, so only
/// what is written plainly counts: "Season 2", "2nd Season", "Third Season",
/// or the [base] title followed by "II" or "2". Null for anything else, such
/// as an arc's name.
abstract final class SeasonNumbers {
  static final _season = RegExp(r'\bseason\s+(\d{1,2})\b');
  static final _ordinal = RegExp(r'\b(\d{1,2})(?:st|nd|rd|th)\s+season\b');
  static final _word = RegExp(
    r'\b(second|third|fourth|fifth|sixth|seventh)\s+season\b',
  );
  static final _part = RegExp(r'\b(?:part|cour)\s+(\d)\b');
  static final _ordinalPart = RegExp(
    r'\b(\d)(?:st|nd|rd|th)\s+(?:part|cour)\b',
  );

  static const _words = {
    'second': 2,
    'third': 3,
    'fourth': 4,
    'fifth': 5,
    'sixth': 6,
    'seventh': 7,
  };
  static const _romans = {
    'ii': 2,
    'iii': 3,
    'iv': 4,
    'v': 5,
    'vi': 6,
    'vii': 7,
  };

  static SeasonNumber? of(MediaTitle title, {MediaTitle? base}) {
    final spellings = _spellings(title);
    for (final spelling in spellings) {
      final season = _written(spelling);
      if (season != null) return (season: season, part: _partOf(spelling));
    }
    if (base == null) return null;
    for (final spelling in spellings) {
      for (final start in _spellings(base)) {
        if (!spelling.startsWith('$start ')) continue;
        final rest = spelling.substring(start.length + 1).trim();
        final number = _romans[rest] ?? int.tryParse(rest);
        if (number != null && number > 1 && number < 20) {
          return (season: number, part: null);
        }
      }
    }
    return null;
  }

  static List<String> _spellings(MediaTitle title) => [
    for (final spelling in {title.english, title.romaji, title.userPreferred})
      if (spelling != null && spelling.isNotEmpty) spelling.toLowerCase(),
  ];

  static int? _written(String text) {
    final digits = (_season.firstMatch(text) ?? _ordinal.firstMatch(text))
        ?.group(1);
    if (digits != null) return int.parse(digits);
    return _words[_word.firstMatch(text)?.group(1)];
  }

  static int? _partOf(String text) => int.tryParse(
    (_part.firstMatch(text) ?? _ordinalPart.firstMatch(text))?.group(1) ?? '',
  );
}
