import 'dart:math' as math;

import 'package:anix/data/repositories/rate_limit_retry.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/mal_import_queries.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/utils/chunks.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// What AniList has for a favourite.
typedef _Match = ({int id, String? name, String? imageUrl});

/// Finds the AniList counterpart of each MyAnimeList favourite and whether the
/// viewer already has it favourited. Used by `MalImportRepository`.
class MalFavoritesMatcher {
  MalFavoritesMatcher(this._graphql);

  static const int _idsPerRequest = 50;
  static const int _searchesPerRequest = 20;
  static const int _maxFavouritePages = 20;

  final AniListGraphqlService _graphql;

  /// Fills AniList ids/names/images and `alreadyFavorited` on [items]; the
  /// matched ones not yet favourited come back selected.
  Future<List<MalFavoriteItem>> matchAndCheck(
    List<MalFavoriteItem> items, {
    bool Function()? isCancelled,
  }) async {
    if (items.isEmpty) return const [];
    final cancelled = isCancelled ?? () => false;
    final matches = await _findMatches(items, isCancelled: cancelled);
    final favourited = await viewerFavouriteIds(isCancelled: cancelled);

    return [
      for (final item in items)
        if (matches[(item.category, item.malId)] case final match?)
          item.copyWith(
            aniListId: match.id,
            aniListName: match.name,
            aniListImageUrl: match.imageUrl,
            alreadyFavorited: favourited[item.category]!.contains(match.id),
            selected: !favourited[item.category]!.contains(match.id),
          )
        else
          item.copyWith(alreadyFavorited: false, selected: false),
    ];
  }

  /// Anime and manga are looked up by MyAnimeList id, the rest by name.
  Future<Map<(MalFavoriteCategory, int), _Match>> _findMatches(
    List<MalFavoriteItem> items, {
    required bool Function() isCancelled,
  }) async {
    List<List<int>> idChunks(MalFavoriteCategory category) => {
      for (final item in items)
        if (item.category == category) item.malId,
    }.toList().chunks(_idsPerRequest);

    final anime = idChunks(MalFavoriteCategory.anime);
    final manga = idChunks(MalFavoriteCategory.manga);
    final searches = [
      for (final item in items)
        if (item.category != MalFavoriteCategory.anime &&
            item.category != MalFavoriteCategory.manga)
          item,
    ].chunks(_searchesPerRequest);

    final matches = <(MalFavoriteCategory, int), _Match>{};
    final requests = [
      anime.length,
      manga.length,
      searches.length,
    ].reduce(math.max);
    for (var i = 0; i < requests; i++) {
      final searched = searches.elementAtOrNull(i) ?? const [];
      final request = MalImportQueries.favoritesMatch(
        animeIds: anime.elementAtOrNull(i) ?? const [],
        mangaIds: manga.elementAtOrNull(i) ?? const [],
        searchItems: searched,
      );
      final data = await runWithRateLimitRetry(
        () => _graphql.query(
          request.document,
          variables: request.variables,
          maxWait: Duration.zero,
        ),
        isCancelled: isCancelled,
      );

      for (final (page, category) in const [
        ('animePage', MalFavoriteCategory.anime),
        ('mangaPage', MalFavoriteCategory.manga),
      ]) {
        for (final media in data.object(page).objects('media')) {
          final id = media.integer('id');
          final idMal = media.integer('idMal');
          if (id <= 0 || idMal <= 0) continue;
          final title = media.object('title');
          matches[(category, idMal)] = (
            id: id,
            name:
                title.textOrNull('userPreferred') ?? title.textOrNull('romaji'),
            imageUrl: media.object('coverImage').textOrNull('medium'),
          );
        }
      }
      for (final (j, item) in searched.indexed) {
        final found = switch (item.category) {
          MalFavoriteCategory.character =>
            data.object('c$j').objects('characters'),
          MalFavoriteCategory.staff => data.object('s$j').objects('staff'),
          _ => data.object('st$j').objects('studios'),
        }.firstOrNull;
        final id = found?.integer('id') ?? 0;
        if (found == null || id <= 0) continue;
        matches[(item.category, item.malId)] = (
          id: id,
          name: item.category == MalFavoriteCategory.studio
              ? found.textOrNull('name')
              : found.object('name').textOrNull('full'),
          imageUrl: found.object('image').textOrNull('medium'),
        );
      }
    }
    return matches;
  }

  /// AniList ids of what the viewer already has favourited.
  Future<Map<MalFavoriteCategory, Set<int>>> viewerFavouriteIds({
    required bool Function() isCancelled,
  }) async {
    const fields = {
      MalFavoriteCategory.anime: 'anime',
      MalFavoriteCategory.manga: 'manga',
      MalFavoriteCategory.character: 'characters',
      MalFavoriteCategory.staff: 'staff',
      MalFavoriteCategory.studio: 'studios',
    };
    final ids = {for (final category in fields.keys) category: <int>{}};
    var hasMore = true;
    for (var page = 1; hasMore && page <= _maxFavouritePages; page++) {
      if (isCancelled()) break;
      final data = await runWithRateLimitRetry(
        () => _graphql.query(
          MalImportQueries.viewerFavouriteIds,
          variables: {'page': page},
          forceRefresh: true,
          maxWait: Duration.zero,
        ),
        isCancelled: isCancelled,
      );
      final favourites = data.object('Viewer').object('favourites');
      hasMore = false;
      for (final MapEntry(key: category, value: field) in fields.entries) {
        final found = favourites.object(field);
        ids[category]!.addAll(
          found.objects('nodes').map((node) => node.integer('id')),
        );
        hasMore |= found.object('pageInfo').flag('hasNextPage');
      }
    }
    return ids;
  }
}
