import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// What AniList counts about one part of a list: a genre, a score, a format…
class ListStat {
  const ListStat({
    required this.count,
    this.meanScore = 0,
    this.minutesWatched = 0,
    this.chaptersRead = 0,
  });

  ListStat.fromJson(Map<String, dynamic> json)
    : count = json.integer('count'),
      meanScore = json.decimal('meanScore'),
      minutesWatched = json.integer('minutesWatched'),
      chaptersRead = json.integer('chaptersRead');

  final int count;
  final double meanScore;
  final int minutesWatched;
  final int chaptersRead;

  double get daysWatched => minutesWatched / 1440.0;
}

class GenreStat extends ListStat {
  const GenreStat({
    required this.genre,
    required super.count,
    super.meanScore,
    super.minutesWatched,
    super.chaptersRead,
  });

  GenreStat.fromJson(super.json) : genre = json.text('genre'), super.fromJson();

  final String genre;
}

class ScoreStat extends ListStat {
  const ScoreStat({
    required this.score,
    required super.count,
    super.minutesWatched,
    super.chaptersRead,
  });

  ScoreStat.fromJson(super.json)
    : score = json.integer('score'),
      super.fromJson();

  final int score;
}

class FormatStat extends ListStat {
  const FormatStat({
    required this.format,
    required super.count,
    super.meanScore,
    super.minutesWatched,
    super.chaptersRead,
  });

  FormatStat.fromJson(super.json)
    : format = json.text('format', 'OTHER'),
      super.fromJson();

  final String format;
}

class StatusStat extends ListStat {
  const StatusStat({
    required this.status,
    required super.count,
    super.meanScore,
    super.minutesWatched,
    super.chaptersRead,
  });

  StatusStat.fromJson(super.json)
    : status = json.text('status', 'CURRENT'),
      super.fromJson();

  final String status;
}

class LengthStat extends ListStat {
  const LengthStat({
    required this.length,
    required super.count,
    super.meanScore,
    super.minutesWatched,
    super.chaptersRead,
  });

  LengthStat.fromJson(super.json)
    : length = json.text('length').trim().isEmpty
          ? null
          : json.text('length').trim(),
      super.fromJson();

  final String? length;

  int get sortOrder => switch (length) {
    '1' => 0,
    '2-6' => 1,
    '7-16' => 2,
    '17-28' => 3,
    '29-55' => 4,
    '56-100' => 5,
    '101+' => 6,
    null || '' => 99,
    _ => 50,
  };
}

class ReleaseYearStat extends ListStat {
  const ReleaseYearStat({
    required this.releaseYear,
    required super.count,
    super.meanScore,
    super.minutesWatched,
    super.chaptersRead,
  });

  ReleaseYearStat.fromJson(super.json)
    : releaseYear = json.integer('releaseYear'),
      super.fromJson();

  final int releaseYear;
}

class StudioStat extends ListStat {
  const StudioStat({
    required this.studioId,
    required this.name,
    required super.count,
    super.meanScore,
    this.isAnimationStudio = true,
  });

  StudioStat.fromJson(super.json)
    : studioId = json.object('studio').integer('id'),
      name = json.object('studio').text('name').trim(),
      isAnimationStudio = json
          .object('studio')
          .flag('isAnimationStudio', fallback: true),
      super.fromJson();

  final int studioId;
  final String name;
  final bool isAnimationStudio;
}

class MediaStatsSummary {
  const MediaStatsSummary({
    this.count = 0,
    this.meanScore = 0,
    this.minutesWatched = 0,
    this.episodesWatched = 0,
    this.chaptersRead = 0,
    this.volumesRead = 0,
    this.genres = const [],
    this.scores = const [],
    this.formats = const [],
    this.statuses = const [],
    this.studios = const [],
    this.lengths = const [],
    this.releaseYears = const [],
  });

  final int count;
  final double meanScore;
  final int minutesWatched;
  final int episodesWatched;
  final int chaptersRead;
  final int volumesRead;
  final List<GenreStat> genres;
  final List<ScoreStat> scores;
  final List<FormatStat> formats;
  final List<StatusStat> statuses;
  final List<StudioStat> studios;
  final List<LengthStat> lengths;
  final List<ReleaseYearStat> releaseYears;

  double get daysWatched => minutesWatched / 1440.0;

  factory MediaStatsSummary.fromJson(Map<String, dynamic> json) {
    // Without the groups nothing was counted in, in the order of [compare].
    List<T> stats<T extends ListStat>(
      String key,
      T Function(Map<String, dynamic> json) parse,
      int Function(T a, T b) compare,
    ) => [
      for (final item in json.objects(key).map(parse))
        if (item.count > 0) item,
    ]..sort(compare);

    int mostFirst(ListStat a, ListStat b) => b.count.compareTo(a.count);

    return MediaStatsSummary(
      count: json.integer('count'),
      meanScore: json.decimal('meanScore'),
      minutesWatched: json.integer('minutesWatched'),
      episodesWatched: json.integer('episodesWatched'),
      chaptersRead: json.integer('chaptersRead'),
      volumesRead: json.integer('volumesRead'),
      genres: stats('genres', GenreStat.fromJson, mostFirst),
      scores: stats(
        'scores',
        ScoreStat.fromJson,
        (a, b) => a.score.compareTo(b.score),
      ),
      formats: stats('formats', FormatStat.fromJson, mostFirst),
      statuses: stats('statuses', StatusStat.fromJson, mostFirst),
      studios: stats(
        'studios',
        StudioStat.fromJson,
        mostFirst,
      ).where((studio) => studio.name.isNotEmpty).toList(),
      lengths: stats(
        'lengths',
        LengthStat.fromJson,
        (a, b) => a.sortOrder.compareTo(b.sortOrder),
      ),
      releaseYears: stats(
        'releaseYears',
        ReleaseYearStat.fromJson,
        (a, b) => a.releaseYear.compareTo(b.releaseYear),
      ).where((year) => year.releaseYear > 0).toList(),
    );
  }
}

class ActivityHistoryEntry {
  const ActivityHistoryEntry({
    required this.date,
    required this.amount,
    required this.level,
  });

  final int date;
  final int amount;
  final int level;

  DateTime get dateTime =>
      DateTime.fromMillisecondsSinceEpoch(date * 1000, isUtc: true).toLocal();

  factory ActivityHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ActivityHistoryEntry(
      date: json.integer('date'),
      amount: json.integer('amount'),
      level: json.integer('level').clamp(0, 4),
    );
  }
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.bannerUrl,
    this.about,
    this.scoreFormat = 'POINT_10_DECIMAL',
    this.animeStats = const MediaStatsSummary(),
    this.mangaStats = const MediaStatsSummary(),
    this.activityHistory = const [],
    this.favouriteAnimeIds = const {},
    this.favouriteMangaIds = const {},
    this.favouriteCharacterIds = const {},
  });

  final int id;
  final String name;
  final String? avatarUrl;
  final String? bannerUrl;
  final String? about;
  final String scoreFormat;
  final MediaStatsSummary animeStats;
  final MediaStatsSummary mangaStats;
  final List<ActivityHistoryEntry> activityHistory;
  final Set<int> favouriteAnimeIds;
  final Set<int> favouriteMangaIds;
  final Set<int> favouriteCharacterIds;

  UserProfile withFavourite(Media media, {required bool favourite}) {
    Set<int> edited(Set<int> ids, MediaType type) =>
        media.type == type ? _edited(ids, media.id, favourite) : ids;
    return _withFavourites(
      anime: edited(favouriteAnimeIds, MediaType.anime),
      manga: edited(favouriteMangaIds, MediaType.manga),
    );
  }

  UserProfile withFavouriteCharacter(int id, {required bool favourite}) =>
      _withFavourites(
        characters: _edited(favouriteCharacterIds, id, favourite),
      );

  static Set<int> _edited(Set<int> ids, int id, bool favourite) =>
      favourite ? {...ids, id} : ids.difference({id});

  UserProfile _withFavourites({
    Set<int>? anime,
    Set<int>? manga,
    Set<int>? characters,
  }) {
    return UserProfile(
      id: id,
      name: name,
      avatarUrl: avatarUrl,
      bannerUrl: bannerUrl,
      about: about,
      scoreFormat: scoreFormat,
      animeStats: animeStats,
      mangaStats: mangaStats,
      activityHistory: activityHistory,
      favouriteAnimeIds: anime ?? favouriteAnimeIds,
      favouriteMangaIds: manga ?? favouriteMangaIds,
      favouriteCharacterIds: characters ?? favouriteCharacterIds,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final statistics = json.object('statistics');
    final favourites = json.object('favourites');
    Set<int> favouriteIds(String key) => {
      for (final node in favourites.object(key).objects('nodes'))
        ?node.integerOrNull('id'),
    };

    return UserProfile(
      id: json.integer('id'),
      name: json.text('name'),
      avatarUrl: json.pictureUrl('avatar'),
      bannerUrl: json.textOrNull('bannerImage'),
      about: json.textOrNull('about'),
      scoreFormat: json
          .object('mediaListOptions')
          .text('scoreFormat', 'POINT_10_DECIMAL'),
      animeStats: MediaStatsSummary.fromJson(statistics.object('anime')),
      mangaStats: MediaStatsSummary.fromJson(statistics.object('manga')),
      activityHistory: [
        for (final day in json.object('stats').objects('activityHistory'))
          if (day.integer('date') > 0) ActivityHistoryEntry.fromJson(day),
      ]..sort((a, b) => a.date.compareTo(b.date)),
      favouriteAnimeIds: favouriteIds('anime'),
      favouriteMangaIds: favouriteIds('manga'),
      favouriteCharacterIds: favouriteIds('characters'),
    );
  }
}

/// Kind of a list activity, read from AniList's (English) `status` text.
enum ListActivityKind {
  watched,
  read,
  completed,
  plansToRead,
  plansToWatch,
  dropped,
  paused,
  other,
}

/// A classified list activity; [range] is the episode/chapter range, if any.
typedef ListActivityAction = ({ListActivityKind kind, String? range});

ListActivityKind classifyListActivity(String statusText, MediaType type) {
  final lower = statusText.toLowerCase();
  if (lower.contains('watched episode')) {
    return ListActivityKind.watched;
  }
  if (lower.contains('read chapter')) {
    return ListActivityKind.read;
  }
  if (lower.contains('completed')) return ListActivityKind.completed;
  if (lower.contains('plans to read')) return ListActivityKind.plansToRead;
  if (lower.contains('plans to')) {
    return type == MediaType.manga
        ? ListActivityKind.plansToRead
        : ListActivityKind.plansToWatch;
  }
  if (lower.contains('dropped')) return ListActivityKind.dropped;
  if (lower.contains('paused')) return ListActivityKind.paused;
  return ListActivityKind.other;
}
