/// GraphQL for the MyAnimeList import: id lookups, favourites matching and
/// the batched list/favourite mutations.
///
/// Batched documents are built at runtime with one alias per item (`p0`,
/// `e0`, `f0`…, and `animePage`/`mangaPage`/`c0`/`s0`/`st0` for favourites);
/// the repositories read the response back by those aliases.
library;

import 'package:anix/data/services/mal_import_service.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';

/// A document plus its variables.
typedef GraphqlRequest = ({String document, Map<String, dynamic> variables});

abstract final class MalImportQueries {
  static const String viewerFavouriteIds = '''
      query (\$page: Int) {
        Viewer {
          favourites {
            anime(page: \$page, perPage: 50) {
              nodes { id }
              pageInfo { hasNextPage }
            }
            manga(page: \$page, perPage: 50) {
              nodes { id }
              pageInfo { hasNextPage }
            }
            characters(page: \$page, perPage: 50) {
              nodes { id }
              pageInfo { hasNextPage }
            }
            staff(page: \$page, perPage: 50) {
              nodes { id }
              pageInfo { hasNextPage }
            }
            studios(page: \$page, perPage: 50) {
              nodes { id }
              pageInfo { hasNextPage }
            }
          }
        }
      }
    ''';

  static const String userListIndex = '''
      query (\$userName: String, \$type: MediaType) {
        MediaListCollection(userName: \$userName, type: \$type) {
          lists {
            entries {
              mediaId
              media {
                idMal
              }
            }
          }
        }
      }
    ''';

  /// AniList ids for MAL ids, one `p<k>` page alias per group (≤ 50 ids each).
  static GraphqlRequest mediaIdsByMalIdGroups(
    List<List<int>> group,
    MediaType type,
  ) {
    final varDecls = <String>['\$type: MediaType'];
    final variables = <String, dynamic>{'type': type.apiValue};
    final fields = <String>[];

    for (var k = 0; k < group.length; k++) {
      varDecls.add('\$ids$k: [Int]');
      variables['ids$k'] = group[k];
      fields.add('''
          p$k: Page(perPage: 50) {
            media(idMal_in: \$ids$k, type: \$type) {
              id
              idMal
            }
          }
        ''');
    }
    final document =
        'query (${varDecls.join(', ')}) {\n${fields.join('\n')}\n}';
    return (document: document, variables: variables);
  }

  /// Matches favourites: anime/manga by MAL id, characters/staff/studios by
  /// name search.
  static GraphqlRequest favoritesMatch({
    required List<int> animeIds,
    required List<int> mangaIds,
    required List<MalFavoriteItem> searchItems,
  }) {
    final varDecls = <String>[];
    final fields = <String>[];
    final variables = <String, dynamic>{};

    if (animeIds.isNotEmpty) {
      varDecls.add('\$animeIds: [Int]');
      variables['animeIds'] = animeIds;
      fields.add('''
        animePage: Page(perPage: 50) {
          media(idMal_in: \$animeIds, type: ANIME) {
            id
            idMal
            title { userPreferred romaji }
            coverImage { medium }
          }
        }
      ''');
    }

    if (mangaIds.isNotEmpty) {
      varDecls.add('\$mangaIds: [Int]');
      variables['mangaIds'] = mangaIds;
      fields.add('''
        mangaPage: Page(perPage: 50) {
          media(idMal_in: \$mangaIds, type: MANGA) {
            id
            idMal
            title { userPreferred romaji }
            coverImage { medium }
          }
        }
      ''');
    }

    for (var j = 0; j < searchItems.length; j++) {
      final item = searchItems[j];
      switch (item.category) {
        case MalFavoriteCategory.character:
          final varName = 'c$j';
          varDecls.add('\$$varName: String');
          variables[varName] = MalImportService.flipMalName(item.name);
          fields.add('''
            $varName: Page(perPage: 1) {
              characters(search: \$$varName) {
                id
                name { full }
                image { medium }
              }
            }
          ''');
        case MalFavoriteCategory.staff:
          final varName = 's$j';
          varDecls.add('\$$varName: String');
          variables[varName] = MalImportService.flipMalName(item.name);
          fields.add('''
            $varName: Page(perPage: 1) {
              staff(search: \$$varName) {
                id
                name { full }
                image { medium }
              }
            }
          ''');
        case MalFavoriteCategory.studio:
          final varName = 'st$j';
          varDecls.add('\$$varName: String');
          variables[varName] = item.name.trim();
          fields.add('''
            $varName: Page(perPage: 1) {
              studios(search: \$$varName) {
                id
                name
              }
            }
          ''');
        case MalFavoriteCategory.anime:
        case MalFavoriteCategory.manga:
      }
    }

    final document =
        'query (${varDecls.join(', ')}) {\n${fields.join('\n')}\n}';
    return (document: document, variables: variables);
  }

  /// One `SaveMediaListEntry` alias (`e<i>`) per entry.
  static GraphqlRequest saveListEntries(
    List<({MalListEntry entry, int mediaId})> batch, {
    required bool useFallbackDates,
  }) {
    final varDecls = <String>[];
    final mutations = <String>[];
    final variables = <String, dynamic>{};

    for (var i = 0; i < batch.length; i++) {
      final entry = batch[i].entry;
      final mediaId = batch[i].mediaId;
      final args = <String>[];

      void addVar(String suffix, String gqlType, String argName, dynamic val) {
        final vName = '$suffix$i';
        varDecls.add('\$$vName: $gqlType');
        variables[vName] = val;
        args.add('$argName: \$$vName');
      }

      addVar('m', 'Int', 'mediaId', mediaId);
      addVar('st', 'MediaListStatus', 'status', entry.status.apiValue);
      addVar('p', 'Int', 'progress', entry.progress);

      if (entry.score > 0) {
        addVar('sr', 'Int', 'scoreRaw', entry.score * 10);
      }
      if (entry.type == MediaType.manga &&
          entry.progressVolumes != null &&
          entry.progressVolumes! > 0) {
        addVar('pv', 'Int', 'progressVolumes', entry.progressVolumes);
      }
      if (entry.repeat > 0) {
        addVar('r', 'Int', 'repeat', entry.repeat);
      }
      final notes = entry.notes?.trim();
      if (notes != null && notes.isNotEmpty) {
        addVar('n', 'String', 'notes', notes);
      }
      final start = entry.effectiveStartedAt(useFallbackDates);
      if (start != null && start.isValid) {
        addVar('sa', 'FuzzyDateInput', 'startedAt', start.toAniListInput());
      }
      final finish = entry.effectiveCompletedAt(useFallbackDates);
      if (finish != null && finish.isValid) {
        addVar('ca', 'FuzzyDateInput', 'completedAt', finish.toAniListInput());
      }

      mutations.add('''
        e$i: SaveMediaListEntry(${args.join(', ')}) {
          id
          mediaId
        }
      ''');
    }
    final document =
        'mutation (${varDecls.join(', ')}) {\n${mutations.join('\n')}\n}';
    return (document: document, variables: variables);
  }

  /// One `ToggleFavourite` alias (`f<i>`) per favourite.
  static GraphqlRequest toggleFavourites(List<MalFavoriteItem> batch) {
    final varDecls = <String>[];
    final mutations = <String>[];
    final variables = <String, dynamic>{};

    for (var i = 0; i < batch.length; i++) {
      final item = batch[i];
      final vName = 'id$i';
      varDecls.add('\$$vName: Int');
      variables[vName] = item.aniListId;

      final String argName;
      final String selection;
      switch (item.category) {
        case MalFavoriteCategory.anime:
          argName = 'animeId';
          selection = 'anime { nodes { id } }';
        case MalFavoriteCategory.manga:
          argName = 'mangaId';
          selection = 'manga { nodes { id } }';
        case MalFavoriteCategory.character:
          argName = 'characterId';
          selection = 'characters { nodes { id } }';
        case MalFavoriteCategory.staff:
          argName = 'staffId';
          selection = 'staff { nodes { id } }';
        case MalFavoriteCategory.studio:
          argName = 'studioId';
          selection = 'studios { nodes { id } }';
      }

      mutations.add('''
        f$i: ToggleFavourite($argName: \$$vName) {
          $selection
        }
      ''');
    }
    final document =
        'mutation (${varDecls.join(', ')}) {\n${mutations.join('\n')}\n}';
    return (document: document, variables: variables);
  }
}
