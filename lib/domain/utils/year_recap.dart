import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';

/// A title finished in the year and the viewer's score, out of 10 (0: none).
typedef YearTitle = ({Media media, double score, int? month});

/// What finished in one month: how many, and the best of them.
typedef YearMonth = ({int count, Media? best});

/// What someone finished in one year, by the dates on their lists.
///
/// It becomes a picture that leaves the app, so adult titles and private
/// entries never get in, not even as a number.
class YearRecap {
  const YearRecap._({
    required this.year,
    required this.animeCount,
    required this.mangaCount,
    required this.animeMinutes,
    required this.chapters,
    required this.ranked,
    required this.hasFavourite,
    required this.genres,
    required this.months,
  });

  factory YearRecap.of(
    Iterable<MediaListEntry> entries, {
    required int year,
    required String scoreFormat,
    Set<int> favouriteIds = const {},
  }) {
    final titles = <YearTitle>[];
    final genreCounts = <String, int>{};
    var animeCount = 0;
    var animeMinutes = 0;
    var chapters = 0;
    for (final entry in entries) {
      if (!_counts(entry, year)) continue;
      final media = entry.media;
      titles.add((
        media: media,
        score: DuoComparison.normalizeScore(entry.score, scoreFormat) / 10,
        month: entry.completedAt.month,
      ));
      final units = media.totalUnits ?? entry.progress;
      if (media.type == MediaType.anime) {
        animeCount++;
        animeMinutes += units * (media.duration ?? 0);
      } else {
        chapters += units;
      }
      for (final genre in media.genres) {
        genreCounts[genre] = (genreCounts[genre] ?? 0) + 1;
      }
    }

    int favourite(YearTitle title) =>
        favouriteIds.contains(title.media.id) ? 1 : 0;
    // Between equal scores: their favourites, then what most people like.
    titles.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      final byHeart = favourite(b).compareTo(favourite(a));
      if (byHeart != 0) return byHeart;
      final byAverage = (b.media.averageScore ?? 0).compareTo(
        a.media.averageScore ?? 0,
      );
      return byAverage != 0 ? byAverage : a.media.id.compareTo(b.media.id);
    });
    final first = titles.firstOrNull;

    final genres = genreCounts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return YearRecap._(
      year: year,
      animeCount: animeCount,
      mangaCount: titles.length - animeCount,
      animeMinutes: animeMinutes,
      chapters: chapters,
      ranked: titles,
      hasFavourite: first != null && (first.score > 0 || favourite(first) == 1),
      genres: [
        for (final genre in genres.take(3))
          (name: genre.key, count: genre.value),
      ],
      months: [
        for (var month = 1; month <= 12; month++)
          _monthOf(titles.where((title) => title.month == month)),
      ],
    );
  }

  /// The year to look back on at [now]: December and the January after it.
  static int? yearInSeason(DateTime now) => switch (now.month) {
    12 => now.year,
    1 => now.year - 1,
    _ => null,
  };

  static bool hasTitles(Iterable<MediaListEntry> entries, int year) =>
      entries.any((entry) => _counts(entry, year));

  static bool _counts(MediaListEntry entry, int year) =>
      entry.completedAt.year == year &&
      (entry.status == MediaListStatus.completed ||
          entry.status == MediaListStatus.repeating) &&
      !entry.isPrivate &&
      !entry.media.isAdult;

  static YearMonth _monthOf(Iterable<YearTitle> titles) =>
      (count: titles.length, best: titles.firstOrNull?.media);

  final int year;
  final int animeCount;
  final int mangaCount;
  final int animeMinutes;
  final int chapters;

  /// Every title, best scored first.
  final List<YearTitle> ranked;

  /// Whether the first of [ranked] is there by their score or heart, not
  /// just because something has to be first.
  final bool hasFavourite;

  /// Up to three, most common first.
  final List<({String name, int count})> genres;

  /// January to December. A date without a month is in none.
  final List<YearMonth> months;

  int get count => ranked.length;
  int get animeHours => (animeMinutes / 60).round();
  int get animeDays => (animeMinutes / 1440).round();

  /// 1–12, the first of the fullest ones; null when no month is known.
  int? get busiestMonth {
    var busiest = 0;
    for (var i = 1; i < 12; i++) {
      if (months[i].count > months[busiest].count) busiest = i;
    }
    return months[busiest].count == 0 ? null : busiest + 1;
  }
}
