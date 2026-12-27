import 'dart:async';

import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/repositories/favourite_edits.dart';
import 'package:anix/data/repositories/media_list_parsing.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/media_queries.dart';
import 'package:anix/data/services/saved_list_edits.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/anilist_page.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/search_suggestions.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/domain/models/trending_title.dart';
import 'package:anix/domain/models/year_range.dart';
import 'package:anix/domain/utils/json_reading.dart';
import 'package:anix/domain/utils/tag_filter.dart';
import 'package:flutter/foundation.dart';

typedef MediaPageResult = AniListPage<Media>;

class MediaRepository {
  MediaRepository({
    required AniListGraphqlService graphqlService,
    this._accountOptions,
  }) : _graphql = graphqlService;

  final AniListGraphqlService _graphql;
  final AccountOptionsRepository? _accountOptions;
  late final FavouriteEdits _favouriteEdits = FavouriteEdits(_graphql);

  final _savedEntries = StreamController<MediaListEntry>.broadcast();

  /// Each list entry AniList saved for the viewer, which may have posted an
  /// activity too.
  Stream<MediaListEntry> get savedEntries => _savedEntries.stream;

  @protected
  void announceSaved(MediaListEntry entry) => _savedEntries.add(entry);

  /// Fetches all entries for [userName] and [type], deduplicated by `mediaId`.
  Future<List<MediaListEntry>> getUserList({
    required String userName,
    required MediaType type,
    bool forceRefresh = false,
  }) async {
    final data = await _graphql.query(
      MediaQueries.mediaListCollectionQuery,
      variables: {'userName': userName, 'type': type.apiValue},
      cacheTtl: const Duration(minutes: 2),
      forceRefresh: forceRefresh,
    );
    return parseUserList(_accountOptions.tracked(data));
  }

  /// [getUserList] as other people's lists and comparisons show it: without
  /// adult titles unless the account shows them. The user's own list screens
  /// read [getUserList], which never hides what they track.
  Future<List<MediaListEntry>> getVisibleUserList({
    required String userName,
    required MediaType type,
    bool forceRefresh = false,
  }) async {
    final entries = await getUserList(
      userName: userName,
      type: type,
      forceRefresh: forceRefresh,
    );
    if (_accountOptions.showsAdult) return entries;
    return [
      for (final entry in entries)
        if (!entry.media.isAdult) entry,
    ];
  }

  /// What [getUserList] answered last, maybe in an earlier launch, with the
  /// edits made since; null when nothing is saved.
  Future<List<MediaListEntry>?> savedUserList({
    required String userName,
    required MediaType type,
  }) async {
    final data = await _graphql.readSaved(
      MediaQueries.mediaListCollectionQuery,
      variables: {'userName': userName, 'type': type.apiValue},
    );
    return data == null ? null : parseUserList(_accountOptions.tracked(data));
  }

  /// The sequels and prequels around [userName]'s list, for grouping it by
  /// series. Never waits for quota: without them the list just isn't grouped.
  Future<SeriesLinks> getSeriesLinks({
    required String userName,
    required MediaType type,
    bool forceRefresh = false,
  }) async {
    final data = await _graphql.query(
      MediaQueries.seriesLinksQuery,
      variables: {'userName': userName, 'type': type.apiValue},
      cacheTtl: const Duration(minutes: 10),
      forceRefresh: forceRefresh,
      maxWait: Duration.zero,
    );
    return parseSeriesLinks(data, type, showsAdult: _accountOptions.showsAdult);
  }

  /// The tags of each title of [userName]'s list by media id, for filtering
  /// it. Those that spoil a title are left out: a filter would tell them.
  /// Never waits for quota.
  Future<Map<int, Set<String>>> getListTags({
    required String userName,
    required MediaType type,
  }) async {
    final data = _accountOptions.visible(
      await _graphql.query(
        MediaQueries.listTagsQuery,
        variables: {'userName': userName, 'type': type.apiValue},
        cacheTtl: const Duration(minutes: 10),
        maxWait: Duration.zero,
      ),
    );
    return parseListTags(data);
  }

  /// The name of every tag the account may see, in alphabetical order.
  Future<List<String>> getTagNames() async {
    final data = _accountOptions.visible(
      await _graphql.query(
        MediaQueries.tagCollectionQuery,
        cacheTtl: const Duration(hours: 12),
        publicData: true,
        maxWait: Duration.zero,
      ),
    );
    return [
      for (final tag in data.objects('MediaTagCollection'))
        if (tag.text('name').isNotEmpty) tag.text('name'),
    ]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  /// What [getSeriesLinks] answered last, maybe in an earlier launch.
  Future<SeriesLinks?> savedSeriesLinks({
    required String userName,
    required MediaType type,
  }) async {
    final data = await _graphql.readSaved(
      MediaQueries.seriesLinksQuery,
      variables: {'userName': userName, 'type': type.apiValue},
    );
    return data == null
        ? null
        : parseSeriesLinks(data, type, showsAdult: _accountOptions.showsAdult);
  }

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
    final variables = <String, dynamic>{
      if (entryId != null && entryId > 0) 'id': entryId,
      'mediaId': mediaId,
      'status': status.apiValue,
      'progress': progress,
      'progressVolumes': ?progressVolumes,
      'score': ?score,
      'repeat': ?repeat,
      'notes': ?notes,
      'private': ?isPrivate,
      'advancedScores': ?advancedScores,
      'startedAt': ?startedAt?.toJson(),
      'completedAt': ?completedAt?.toJson(),
    };

    final data = await _graphql.query(
      MediaQueries.saveMediaListEntryMutation,
      variables: variables,
    );

    final entryJson = data.objectOrNull('SaveMediaListEntry');
    if (entryJson == null) {
      throw const AniListException(AniListErrorCode.saveEntryFailed);
    }
    _graphql.invalidateCache();
    unawaited(
      _graphql.updateSaved(
        MediaQueries.mediaListCollectionQuery,
        savedListWith(entryJson),
      ),
    );
    final entry = MediaListEntry.fromJson(_accountOptions.tracked(entryJson));
    announceSaved(entry);
    return entry;
  }

  Future<void> deleteEntry({required int entryId}) async {
    final data = await _graphql.query(
      MediaQueries.deleteMediaListEntryMutation,
      variables: {'id': entryId},
    );
    if (!data.object('DeleteMediaListEntry').flag('deleted')) {
      throw const AniListException(AniListErrorCode.removeEntryFailed);
    }
    _graphql.invalidateCache();
    unawaited(
      _graphql.updateSaved(
        MediaQueries.mediaListCollectionQuery,
        savedListWithout(entryId),
      ),
    );
  }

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
    final data = await _graphql.query(
      MediaQueries.discoverMediaQuery,
      variables: _discoverVariables(
        page: page,
        perPage: perPage,
        type: type,
        search: search,
        genres: genres,
        excludedGenres: excludedGenres,
        tags: tags,
        formats: formats,
        status: status,
        season: season,
        seasonYear: seasonYear,
        years: years,
        sort: sort,
      ),
      cacheTtl: const Duration(minutes: 5),
      publicData: true,
      forceRefresh: forceRefresh,
      optional: optional,
    );
    return _parseMediaPage(data, page);
  }

  /// The [perPage] most trending anime with their characters' pictures, for
  /// the opening screen (cached for 5 min, 1 point).
  Future<List<TrendingTitle>> trendingTitles({required int perPage}) async {
    final data = await _graphql.query(
      MediaQueries.trendingTitlesQuery,
      variables: {
        'perPage': perPage,
        if (!_accountOptions.showsAdult) 'isAdult': false,
      },
      cacheTtl: const Duration(minutes: 5),
      publicData: true,
    );
    return [
      for (final json in data.object('Page').objects('media'))
        TrendingTitle.fromJson(json),
    ];
  }

  /// What the same [discoverMedia] read answered last, maybe in an earlier
  /// launch; null when nothing is saved.
  Future<MediaPageResult?> savedDiscoverMedia({
    required int perPage,
    required MediaType type,
    MediaSeason? season,
    int? seasonYear,
    required List<String> sort,
  }) async {
    final data = await _graphql.readSaved(
      MediaQueries.discoverMediaQuery,
      variables: _discoverVariables(
        page: 1,
        perPage: perPage,
        type: type,
        season: season,
        seasonYear: seasonYear,
        sort: sort,
      ),
    );
    return data == null ? null : _parseMediaPage(data, 1);
  }

  Map<String, dynamic> _discoverVariables({
    required int page,
    required int perPage,
    required MediaType type,
    String? search,
    List<String>? genres,
    List<String>? excludedGenres,
    TagFilter tags = TagFilter.none,
    List<String>? formats,
    String? status,
    MediaSeason? season,
    int? seasonYear,
    YearRange? years,
    required List<String> sort,
  }) {
    return {
      'page': page,
      'perPage': perPage,
      'type': type.apiValue,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (genres != null && genres.isNotEmpty) 'genreIn': genres,
      if (excludedGenres != null && excludedGenres.isNotEmpty)
        'genreNotIn': excludedGenres,
      if (tags.included.isNotEmpty) 'tagIn': [...tags.included],
      if (tags.excluded.isNotEmpty) 'tagNotIn': [...tags.excluded],
      if (formats != null && formats.isNotEmpty) 'formatIn': formats,
      if (status != null && status.isNotEmpty) 'status': status,
      if (season != null) 'season': season.apiValue,
      'seasonYear': ?seasonYear,
      if (years != null) ...{
        'startDateGreater': years.startDateGreater,
        'startDateLesser': years.startDateLesser,
      },
      'sort': sort,
      if (!_accountOptions.showsAdult) 'isAdult': false,
    };
  }

  static MediaPageResult _parseMediaPage(Map<String, dynamic> data, int page) {
    return AniListPage.fromJson(
      data['Page'],
      field: 'media',
      page: page,
      parse: Media.fromJson,
    );
  }

  /// Up to [perPage] titles and [characterCount] characters matching
  /// [search], best match first, for the suggestions shown while typing
  /// (light query, cached for 10 min, 2 points).
  /// Optional: throws `rateLimited` instead of spending a slot the rest of
  /// the app may need (see [AniListGraphqlService.hasSpareCapacity]).
  Future<SearchSuggestions> searchSuggestions(
    String search, {
    required MediaType type,
    int perPage = 6,
    int characterCount = 4,
  }) async {
    final text = search.trim();
    if (text.isEmpty) return SearchSuggestions.empty;
    final data = await _graphql.query(
      MediaQueries.searchSuggestionsQuery,
      variables: {
        'search': text,
        'type': type.apiValue,
        'perPage': perPage,
        'characterCount': characterCount,
        if (!_accountOptions.showsAdult) 'isAdult': false,
      },
      cacheTtl: const Duration(minutes: 10),
      publicData: true,
      optional: true,
    );
    return SearchSuggestions(
      media: data.object('Page').objects('media').map(Media.fromJson).toList(),
      characters: data
          .object('characters')
          .objects('characters')
          .map(CharacterSuggestion.fromJson)
          .where((c) => c.character.id > 0 && c.character.name.isNotEmpty)
          .where((c) => !c.isAdult || _accountOptions.showsAdult)
          .toList(),
    );
  }

  /// Titles AniList users recommend to fans of [mediaId], best rated first
  /// (1 point, cached for 10 min). Optional, like [searchSuggestions].
  Future<List<Media>> recommendationsFor(
    int mediaId, {
    int perPage = 25,
  }) async {
    final data = await _graphql.query(
      MediaQueries.recommendationsQuery,
      variables: {'id': mediaId, 'perPage': perPage},
      cacheTtl: const Duration(minutes: 10),
      publicData: true,
      optional: true,
    );
    final nodes = _accountOptions
        .visible(data)
        .object('Media')
        .object('recommendations')
        .objects('nodes');
    return [
      for (final node in nodes)
        if (node.objectOrNull('mediaRecommendation') case final media?)
          Media.fromJson(media),
    ];
  }

  Future<List<AiringScheduleItem>> getWeeklyAiringSchedule({
    bool forceRefresh = false,
  }) async {
    // Whole days where the user is: AniList leaves out both ends.
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + 7);

    const maxPages = 10;
    final allItems = <AiringScheduleItem>[];
    for (var page = 1; page <= maxPages; page++) {
      final data = await _graphql.query(
        MediaQueries.airingScheduleQuery,
        variables: {
          'page': page,
          'perPage': 50,
          'airingAtGreater': start.millisecondsSinceEpoch ~/ 1000 - 1,
          'airingAtLesser': end.millisecondsSinceEpoch ~/ 1000,
        },
        cacheTtl: const Duration(minutes: 10),
        publicData: true,
        forceRefresh: forceRefresh,
      );

      final schedules = AniListPage.fromJson(
        _accountOptions.visible(data)['Page'],
        field: 'airingSchedules',
        page: page,
        parse: AiringScheduleItem.fromJson,
      );
      allItems.addAll(schedules.items.where((item) => item.media.id > 0));
      if (!schedules.hasNextPage) break;
    }

    return allItems;
  }

  Future<Media> getMediaDetails(
    int mediaId, {
    bool forceRefresh = false,
  }) async {
    final data = await _graphql.query(
      MediaQueries.mediaDetailQuery,
      variables: {'id': mediaId},
      cacheTtl: const Duration(minutes: 10),
      publicData: true,
      forceRefresh: forceRefresh,
    );
    final shown = _accountOptions.visible(data);
    final mediaJson = _accountOptions.tracked(shown).objectOrNull('Media');
    if (mediaJson == null) {
      throw const AniListException(AniListErrorCode.mediaNotFound);
    }
    return Media.fromJson(_favouriteEdits.applyTo(mediaJson, 'Media', mediaId));
  }

  /// Makes [media] one of the viewer's favourites, or no longer one.
  ///
  /// AniList can only toggle, so this first asks how it stands: what the
  /// screen shows may be old, and toggling would then do the opposite.
  Future<void> setFavourite(Media media, {required bool favourite}) async {
    final variables = {'id': media.id};
    var isFavourite = _favouriteEdits.justSet('Media', media.id);
    if (isFavourite == null) {
      final current = await _graphql.query(
        MediaQueries.isFavouriteQuery,
        variables: variables,
      );
      final mediaJson = current.objectOrNull('Media');
      if (mediaJson == null) {
        throw const AniListException(AniListErrorCode.mediaNotFound);
      }
      isFavourite = mediaJson.flag('isFavourite');
    }
    if (isFavourite != favourite) {
      await _graphql.query(
        MediaQueries.toggleFavouriteMutation,
        variables: {
          media.type == MediaType.anime ? 'animeId' : 'mangaId': media.id,
        },
      );
    }
    _favouriteEdits.add('Media', media.id, favourite: favourite);
    _graphql
      ..invalidateCache()
      ..dropCached(MediaQueries.mediaDetailQuery, variables: variables);
  }
}
