import 'package:anix/data/services/queries/fragments.dart';

/// Characters and the people who make titles.
///
/// The details carry the viewer's `isFavourite`: changing it drops the cached
/// answer (`PersonMethods`).
abstract final class PersonQueries {
  static const String _personFields = '''
        id
        isFavourite
        favourites
        siteUrl
        name {
          full
          userPreferred
          native
        }
        image {
          large
          medium
        }
        description(asHtml: true)
  ''';

  static const String _linkFields = '''
              id
              siteUrl
              name {
                full
                userPreferred
              }
              image {
                large
                medium
              }
  ''';

  static const String characterDetailQuery =
      '''
    query (\$id: Int!) {
      Character(id: \$id) {
        $_personFields
        media(page: 1, perPage: 8, sort: [POPULARITY_DESC]) {
          edges {
            voiceActors(language: JAPANESE, sort: [RELEVANCE]) {
              $_linkFields
            }
            node {
              ${AniListFragments.mediaSummaryFields}
            }
          }
        }
      }
    }
  ''';

  static const String staffDetailQuery =
      '''
    query (\$id: Int!) {
      Staff(id: \$id) {
        $_personFields
        primaryOccupations
        characterMedia(page: 1, perPage: 25, sort: [POPULARITY_DESC]) {
          edges {
            characterRole
            characters {
              $_linkFields
            }
            node {
              ${AniListFragments.mediaSummaryFields}
            }
          }
        }
        staffMedia(page: 1, perPage: 25, sort: [POPULARITY_DESC]) {
          edges {
            staffRole
            node {
              ${AniListFragments.mediaSummaryFields}
            }
          }
        }
      }
    }
  ''';

  static const String isFavouriteCharacterQuery = r'''
    query ($id: Int) {
      Character(id: $id) {
        id
        isFavourite
      }
    }
  ''';

  static const String isFavouriteStaffQuery = r'''
    query ($id: Int) {
      Staff(id: $id) {
        id
        isFavourite
      }
    }
  ''';

  /// Send one of the two ids.
  static const String toggleFavouriteMutation = r'''
    mutation ($characterId: Int, $staffId: Int) {
      ToggleFavourite(characterId: $characterId, staffId: $staffId) {
        characters(page: 1, perPage: 1) {
          nodes {
            id
          }
        }
      }
    }
  ''';
}
