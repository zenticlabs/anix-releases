import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/credit_queries.dart';
import 'package:anix/domain/models/anilist_page.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// Everyone in a title and behind it, and what a studio made.
class CreditRepository {
  CreditRepository({
    required AniListGraphqlService graphqlService,
    this._accountOptions,
  }) : _graphql = graphqlService;

  final AniListGraphqlService _graphql;
  final AccountOptionsRepository? _accountOptions;

  Future<AniListPage<MediaCharacter>> getMediaCharacters(
    int mediaId, {
    int page = 1,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    final data = await _graphql.query(
      CreditQueries.mediaCharactersQuery,
      variables: {'id': mediaId, 'page': page},
      cacheTtl: const Duration(minutes: 10),
      publicData: true,
      forceRefresh: forceRefresh,
      optional: optional,
    );
    return AniListPage.fromJson(
      data.object('Media')['characters'],
      field: 'edges',
      page: page,
      parse: MediaCharacter.fromEdgeJson,
    );
  }

  Future<AniListPage<MediaStaffMember>> getMediaStaff(
    int mediaId, {
    int page = 1,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    final data = await _graphql.query(
      CreditQueries.mediaStaffQuery,
      variables: {'id': mediaId, 'page': page},
      cacheTtl: const Duration(minutes: 10),
      publicData: true,
      forceRefresh: forceRefresh,
      optional: optional,
    );
    return AniListPage.fromJson(
      data.object('Media')['staff'],
      field: 'edges',
      page: page,
      parse: MediaStaffMember.fromEdgeJson,
    );
  }

  /// What the studio or producer [studioId] worked on.
  Future<AniListPage<Media>> getStudioTitles(
    int studioId, {
    required String sort,
    int page = 1,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    final data = await _graphql.query(
      CreditQueries.studioTitlesQuery,
      variables: {
        'id': studioId,
        'page': page,
        'sort': [sort],
      },
      cacheTtl: const Duration(minutes: 5),
      publicData: true,
      forceRefresh: forceRefresh,
      optional: optional,
    );
    return AniListPage.fromJson(
      _accountOptions.visible(data).object('Studio')['media'],
      field: 'nodes',
      page: page,
      parse: Media.fromJson,
    );
  }
}
