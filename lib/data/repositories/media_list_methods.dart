import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/repositories/media_list_parsing.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/media_queries.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/domain/utils/json_reading.dart';
import 'package:flutter/foundation.dart';

/// Reads the anime and manga lists of the viewer and of other people, and what
/// AniList tells about their titles apart from them.
mixin MediaListMethods {
  @protected
  AniListGraphqlService get graphql;

  @protected
  AccountOptionsRepository? get accountOptions;

  /// Fetches all entries for [userName] and [type], deduplicated by `mediaId`.
  Future<List<MediaListEntry>> getUserList({
    required String userName,
    required MediaType type,
    bool forceRefresh = false,
  }) async {
    final data = await graphql.query(
      MediaQueries.mediaListCollectionQuery,
      variables: {'userName': userName, 'type': type.apiValue},
      cacheTtl: const Duration(minutes: 2),
      forceRefresh: forceRefresh,
    );
    return parseUserList(accountOptions.tracked(data));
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
    return _visible(entries);
  }

  List<MediaListEntry> _visible(List<MediaListEntry> entries) =>
      accountOptions.showsAdult
      ? entries
      : [
          for (final entry in entries)
            if (!entry.media.isAdult) entry,
        ];

  /// [getVisibleUserList] and the system its owner scores in.
  Future<({List<MediaListEntry> entries, String scoreFormat})> getPersonList({
    required String userName,
    required MediaType type,
    bool forceRefresh = false,
  }) async {
    final data = await graphql.query(
      MediaQueries.personListQuery,
      variables: {'userName': userName, 'type': type.apiValue},
      cacheTtl: const Duration(minutes: 2),
      forceRefresh: forceRefresh,
    );
    final options = data
        .object('MediaListCollection')
        .object('user')
        .object('mediaListOptions');
    return (
      entries: _visible(parseUserList(accountOptions.tracked(data))),
      scoreFormat: options.text('scoreFormat'),
    );
  }

  /// What [getUserList] answered last, maybe in an earlier launch, with the
  /// edits made since; null when nothing is saved.
  Future<List<MediaListEntry>?> savedUserList({
    required String userName,
    required MediaType type,
  }) async {
    final data = await graphql.readSaved(
      MediaQueries.mediaListCollectionQuery,
      variables: {'userName': userName, 'type': type.apiValue},
    );
    return data == null ? null : parseUserList(accountOptions.tracked(data));
  }

  /// The sequels and prequels around [userName]'s list, for grouping it by
  /// series. Never waits for quota: without them the list just isn't grouped.
  /// Not cached: who asks keeps what it reads from the answer, a large one.
  Future<SeriesLinks> getSeriesLinks({
    required String userName,
    required MediaType type,
    bool forceRefresh = false,
  }) async {
    final data = await graphql.query(
      MediaQueries.seriesLinksQuery,
      variables: {'userName': userName, 'type': type.apiValue},
      forceRefresh: forceRefresh,
      maxWait: Duration.zero,
    );
    return parseSeriesLinks(data, type, showsAdult: accountOptions.showsAdult);
  }

  /// The tags of each title of [userName]'s list by media id, for filtering
  /// it. Those that spoil a title are left out: a filter would tell them.
  /// Never waits for quota.
  Future<Map<int, Set<String>>> getListTags({
    required String userName,
    required MediaType type,
  }) async {
    final data = await graphql.query(
      MediaQueries.listTagsQuery,
      variables: {'userName': userName, 'type': type.apiValue},
      cacheTtl: const Duration(minutes: 10),
      maxWait: Duration.zero,
    );
    return parseListTags(data, showsAdult: accountOptions.showsAdult);
  }

  /// What [getSeriesLinks] answered last, maybe in an earlier launch.
  Future<SeriesLinks?> savedSeriesLinks({
    required String userName,
    required MediaType type,
  }) async {
    final data = await graphql.readSaved(
      MediaQueries.seriesLinksQuery,
      variables: {'userName': userName, 'type': type.apiValue},
    );
    return data == null
        ? null
        : parseSeriesLinks(data, type, showsAdult: accountOptions.showsAdult);
  }
}
