import 'dart:async';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/domain/models/trending_title.dart';
import 'package:anix/domain/models/year_range.dart';
import 'package:anix/domain/utils/tag_filter.dart';

class FakeMediaRepository extends MediaRepository {
  FakeMediaRepository() : super(graphqlService: AniListGraphqlService());

  /// Acts as a list edit AniList saved.
  void tellSaved(MediaListEntry entry) => announceSaved(entry);

  final Map<MediaType, Completer<List<MediaListEntry>>> pendingLists = {};

  /// What the last [saveEntry] sent.
  double? lastScore;
  List<double>? lastAdvancedScores;
  FuzzyDate? lastCompletedAt;
  List<MediaListEntry> Function(String userName, MediaType type)?
  userListBuilder;
  int saveCalls = 0;
  bool failNextSave = false;
  bool failNextDiscover = false;
  int lastDiscoverPage = 0;
  int discoverCalls = 0;

  @override
  Future<List<MediaListEntry>> getUserList({
    required String userName,
    required MediaType type,
    bool forceRefresh = false,
  }) {
    final completer = pendingLists[type];
    if (completer != null) return completer.future;
    if (userListBuilder != null) {
      return Future.value(userListBuilder!(userName, type));
    }
    return Future.value(const []);
  }

  /// What [getListTags] answers; null fails.
  Map<int, Set<String>>? listTags = const {};

  @override
  Future<Map<int, Set<String>>> getListTags({
    required String userName,
    required MediaType type,
  }) async =>
      listTags ?? (throw const AniListException(AniListErrorCode.offline));

  /// What [getSeriesLinks] answers; none by default.
  SeriesLinks seriesLinks = const SeriesLinks(pairs: [], asked: {});
  int seriesLinksCalls = 0;

  @override
  Future<SeriesLinks> getSeriesLinks({
    required String userName,
    required MediaType type,
    bool forceRefresh = false,
  }) async {
    seriesLinksCalls++;
    return seriesLinks;
  }

  @override
  Future<MediaListEntry> saveEntry({
    int? entryId,
    required int mediaId,
    required MediaListStatus status,
    required int progress,
    int? progressVolumes,
    double? score,
    int? repeat,
    String? notes,
    bool? isPrivate,
    List<double>? advancedScores,
    FuzzyDate? startedAt,
    FuzzyDate? completedAt,
  }) async {
    saveCalls++;
    lastScore = score;
    lastAdvancedScores = advancedScores;
    lastCompletedAt = completedAt;
    if (failNextSave) {
      failNextSave = false;
      throw const AniListException(AniListErrorCode.saveEntryFailed);
    }
    return MediaListEntry(
      id: entryId ?? 99,
      mediaId: mediaId,
      status: status,
      score: score ?? 0,
      progress: progress,
      media: const Media(
        id: 1,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Frieren'),
        episodes: 28,
      ),
    );
  }

  /// Fails as [discoverMedia] does.
  @override
  Future<List<TrendingTitle>> trendingTitles({required int perPage}) async {
    final page = await discoverMedia(perPage: perPage);
    return [for (final media in page.items) TrendingTitle(media: media)];
  }

  @override
  Future<MediaPageResult> discoverMedia({
    int page = 1,
    int perPage = 20,
    MediaType type = MediaType.anime,
    String? search,
    List<String>? genres,
    List<String>? excludedGenres,
    TagFilter tags = TagFilter.none,
    List<String>? formats,
    String? status,
    MediaSeason? season,
    int? seasonYear,
    YearRange? years,
    List<String> sort = const ['TRENDING_DESC', 'POPULARITY_DESC'],
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    discoverCalls++;
    lastDiscoverPage = page;
    if (failNextDiscover) {
      failNextDiscover = false;
      throw const AniListException(AniListErrorCode.offline);
    }
    return MediaPageResult(
      items: [
        Media(
          id: page * 100 + 1,
          type: type,
          title: MediaTitle(userPreferred: 'Title $page'),
        ),
      ],
      hasNextPage: true,
      currentPage: page,
    );
  }
}

class RaceFakeMediaRepository extends MediaRepository {
  RaceFakeMediaRepository() : super(graphqlService: AniListGraphqlService());

  Completer<List<MediaListEntry>>? animeCompleter;
  Completer<List<MediaListEntry>>? mangaCompleter;
  Completer<MediaPageResult>? searchCompleter;
  Completer<MediaListEntry>? saveCompleter;
  bool throwSchedule = false;
  bool throwSave = false;
  int userListCalls = 0;

  @override
  Future<List<MediaListEntry>> getUserList({
    required String userName,
    required MediaType type,
    bool forceRefresh = false,
  }) {
    userListCalls++;
    if (type == MediaType.anime && animeCompleter != null) {
      return animeCompleter!.future;
    }
    if (type == MediaType.manga && mangaCompleter != null) {
      return mangaCompleter!.future;
    }
    return Future.value(const []);
  }

  @override
  Future<MediaListEntry> saveEntry({
    int? entryId,
    required int mediaId,
    required MediaListStatus status,
    required int progress,
    int? progressVolumes,
    double? score,
    int? repeat,
    String? notes,
    bool? isPrivate,
    List<double>? advancedScores,
    FuzzyDate? startedAt,
    FuzzyDate? completedAt,
  }) async {
    if (throwSave) {
      throw const AniListException(AniListErrorCode.saveEntryFailed);
    }
    if (saveCompleter != null) {
      final res = await saveCompleter!.future;
      return res;
    }
    return MediaListEntry(
      id: entryId ?? mediaId,
      mediaId: mediaId,
      status: status,
      score: score ?? 0,
      progress: progress,
      media: Media(
        id: mediaId,
        type: MediaType.anime,
        title: const MediaTitle(userPreferred: 'Item'),
      ),
    );
  }

  @override
  Future<MediaPageResult> discoverMedia({
    int page = 1,
    int perPage = 20,
    MediaType type = MediaType.anime,
    String? search,
    List<String>? genres,
    List<String>? excludedGenres,
    TagFilter tags = TagFilter.none,
    List<String>? formats,
    String? status,
    MediaSeason? season,
    int? seasonYear,
    YearRange? years,
    List<String> sort = const ['TRENDING_DESC', 'POPULARITY_DESC'],
    bool forceRefresh = false,
    bool optional = false,
  }) {
    if (search != null && search.isNotEmpty && searchCompleter != null) {
      return searchCompleter!.future;
    }
    return Future.value(
      MediaPageResult(
        items: [
          Media(
            id: type == MediaType.anime ? 1 : 2,
            type: type,
            title: MediaTitle(userPreferred: type.name),
          ),
        ],
        hasNextPage: false,
        currentPage: page,
      ),
    );
  }

  @override
  Future<List<AiringScheduleItem>> getWeeklyAiringSchedule({
    bool forceRefresh = false,
  }) async {
    if (throwSchedule) {
      throw const AniListException(AniListErrorCode.requestFailed);
    }
    return const [];
  }

  int mediaDetailsCalls = 0;

  /// What [setFavourite] was asked for, and what it fails with.
  final List<bool> favouriteCalls = [];
  Exception? favouriteError;

  @override
  Future<void> setFavourite(Media media, {required bool favourite}) async {
    favouriteCalls.add(favourite);
    if (favouriteError case final error?) throw error;
  }

  @override
  Future<Media> getMediaDetails(
    int mediaId, {
    bool forceRefresh = false,
  }) async {
    mediaDetailsCalls++;
    return Media(
      id: mediaId,
      type: MediaType.anime,
      title: const MediaTitle(userPreferred: 'Frieren'),
      description: 'Jornada após derrotar o Rei Demônio.',
      episodes: 28,
      genres: const ['Adventure', 'Fantasy'],
    );
  }
}

/// Returns a fixed list for every `getUserList` call (empty by default).
class StaticListMediaRepository extends MediaRepository {
  StaticListMediaRepository(
    AniListGraphqlService gql, [
    this.entries = const [],
  ]) : super(graphqlService: gql);

  final List<MediaListEntry> entries;

  @override
  Future<List<MediaListEntry>> getUserList({
    required String userName,
    required MediaType type,
    bool forceRefresh = false,
  }) async => entries;
}
