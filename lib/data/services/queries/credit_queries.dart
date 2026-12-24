import 'package:anix/data/services/queries/fragments.dart';

/// Who is in a title and who made it.
abstract final class CreditQueries {
  /// A character's part in a title, with who voices them in every language.
  static const String characterEdges = '''
          pageInfo {
            hasNextPage
          }
          edges {
            role
            node {
              id
              name {
                full
                userPreferred
              }
              image {
                large
                medium
              }
            }
            voiceActors(sort: [RELEVANCE, ID]) {
              id
              name {
                full
                userPreferred
              }
              languageV2
              image {
                large
              }
            }
          }
  ''';

  static const String staffEdges = '''
          pageInfo {
            hasNextPage
          }
          edges {
            role
            node {
              id
              name {
                full
                userPreferred
              }
              image {
                large
                medium
              }
            }
          }
  ''';

  /// Every character of one title, the main ones first.
  static const String mediaCharactersQuery =
      '''
    query (\$id: Int, \$page: Int) {
      Media(id: \$id) {
        id
        characters(page: \$page, perPage: 25, sort: [ROLE, RELEVANCE, ID]) {
          $characterEdges
        }
      }
    }
  ''';

  static const String mediaStaffQuery =
      '''
    query (\$id: Int, \$page: Int) {
      Media(id: \$id) {
        id
        staff(page: \$page, perPage: 25, sort: [RELEVANCE, ID]) {
          $staffEdges
        }
      }
    }
  ''';

  /// What a studio or producer worked on. `Studio.media` takes no search nor
  /// filters, only an order.
  static const String studioTitlesQuery =
      '''
    query (\$id: Int, \$page: Int, \$sort: [MediaSort]) {
      Studio(id: \$id) {
        id
        media(page: \$page, perPage: 24, sort: \$sort) {
          pageInfo {
            hasNextPage
          }
          nodes {
            ${AniListFragments.mediaSummaryFields}
          }
        }
      }
    }
  ''';
}
