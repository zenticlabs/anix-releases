/// Viewer, user profiles, search and follow graph.
///
/// Verified against AniList GraphQL API v2. Shared selections live in
/// `AniListFragments`; queries interpolate them as `${AniListFragments.x}`.
library;

import 'package:anix/data/services/queries/fragments.dart';

abstract final class UserQueries {
  static const String viewerQuery = '''
    query {
      Viewer {
        id
        name
        about
        bannerImage
        avatar {
          large
          medium
        }
        mediaListOptions {
          scoreFormat
        }
      }
    }
  ''';

  /// The account settings the app can change (`AccountOptions`).
  static const String accountOptionsQuery = '''
    query {
      Viewer {
        id
        options {
          titleLanguage
          staffNameLanguage
          displayAdultContent
        }
        mediaListOptions {
          scoreFormat
          animeList {
            advancedScoring
            advancedScoringEnabled
          }
          mangaList {
            advancedScoring
            advancedScoringEnabled
          }
        }
      }
    }
  ''';

  /// Saves the account settings; only the variables given change.
  static const String updateAccountOptionsMutation = '''
    mutation (
      \$scoreFormat: ScoreFormat,
      \$titleLanguage: UserTitleLanguage,
      \$staffNameLanguage: UserStaffNameLanguage,
      \$displayAdultContent: Boolean,
      \$animeListOptions: MediaListOptionsInput,
      \$mangaListOptions: MediaListOptionsInput
    ) {
      UpdateUser(
        scoreFormat: \$scoreFormat,
        titleLanguage: \$titleLanguage,
        staffNameLanguage: \$staffNameLanguage,
        displayAdultContent: \$displayAdultContent,
        animeListOptions: \$animeListOptions,
        mangaListOptions: \$mangaListOptions
      ) {
        id
        options {
          titleLanguage
          staffNameLanguage
          displayAdultContent
        }
        mediaListOptions {
          scoreFormat
          animeList {
            advancedScoring
            advancedScoringEnabled
          }
          mangaList {
            advancedScoring
            advancedScoringEnabled
          }
        }
      }
    }
  ''';

  static const String userIdentityQuery = '''
    query (\$name: String) {
      User(name: \$name) {
        id
        name
      }
    }
  ''';

  static const String userProfileWithStatsQuery =
      '''
    query (\$name: String) {
      User(name: \$name) {
        id
        name
        about(asHtml: false)
        bannerImage
        avatar {
          large
          medium
        }
        mediaListOptions {
          scoreFormat
        }
        statistics {
          ${AniListFragments.userStatisticsFields}
        }
        favourites {
          anime(page: 1, perPage: 25) {
            nodes {
              id
            }
          }
          manga(page: 1, perPage: 25) {
            nodes {
              id
            }
          }
          characters(page: 1, perPage: 25) {
            nodes {
              id
            }
          }
        }
      }
    }
  ''';

  static const String userFullProfileQuery =
      '''
    query (\$name: String) {
      User(name: \$name) {
        id
        name
        about(asHtml: false)
        bannerImage
        avatar {
          large
          medium
        }
        isFollowing
        isFollower
        isBlocked
        donatorTier
        donatorBadge
        createdAt
        siteUrl
        mediaListOptions {
          scoreFormat
        }
        statistics {
          ${AniListFragments.userStatisticsFields}
        }
        stats {
          activityHistory {
            date
            amount
            level
          }
        }
        favourites {
          anime(page: 1, perPage: 25) {
            nodes {
              ${AniListFragments.mediaSummaryFields}
            }
          }
          manga(page: 1, perPage: 25) {
            nodes {
              ${AniListFragments.mediaSummaryFields}
            }
          }
          characters(page: 1, perPage: 25) {
            nodes {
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
            }
          }
          staff(page: 1, perPage: 25) {
            nodes {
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
            }
          }
          studios(page: 1, perPage: 25) {
            nodes {
              id
              name
              siteUrl
              isAnimationStudio
            }
          }
        }
      }
    }
  ''';

  static const String searchUsersQuery = '''
    query (\$search: String, \$page: Int, \$perPage: Int) {
      Page(page: \$page, perPage: \$perPage) {
        users(search: \$search, sort: [SEARCH_MATCH]) {
          id
          name
          isFollowing
          avatar {
            large
            medium
          }
          statistics {
            anime {
              count
            }
          }
        }
      }
    }
  ''';

  static const String userSocialOverviewQuery =
      '''
    query (\$userId: Int!, \$perPage: Int) {
      followersPage: Page(page: 1, perPage: 1) {
        pageInfo {
          total
        }
        followers(userId: \$userId) {
          id
        }
      }
      followingPage: Page(page: 1, perPage: 1) {
        pageInfo {
          total
        }
        following(userId: \$userId) {
          id
        }
      }
      activitiesPage: Page(page: 1, perPage: \$perPage) {
        pageInfo {
          hasNextPage
          currentPage
        }
        activities(
          userId: \$userId
          type_in: [ANIME_LIST, MANGA_LIST, TEXT]
          sort: [ID_DESC]
        ) {
          ${AniListFragments.feedActivityFields}
        }
      }
    }
  ''';

  static const String followingUsersQuery = '''
    query (\$userId: Int!, \$page: Int, \$perPage: Int) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          total
          hasNextPage
          currentPage
        }
        following(userId: \$userId, sort: [USERNAME]) {
          id
          name
          avatar {
            large
            medium
          }
          mediaListOptions {
            scoreFormat
          }
          statistics {
            anime {
              count
            }
          }
        }
      }
    }
  ''';

  static const String followerUsersQuery = '''
    query (\$userId: Int!, \$page: Int, \$perPage: Int) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          hasNextPage
          currentPage
        }
        followers(userId: \$userId, sort: [USERNAME]) {
          id
          name
          avatar {
            large
            medium
          }
          mediaListOptions {
            scoreFormat
          }
        }
      }
    }
  ''';

  static const String toggleFollowMutation = '''
    mutation (\$userId: Int) {
      ToggleFollow(userId: \$userId) {
        id
        isFollowing
      }
    }
  ''';

  static const String followingCurrentMediaQuery =
      '''
    query (\$page: Int, \$perPage: Int) {
      Page(page: \$page, perPage: \$perPage) {
        mediaList(
          isFollowing: true
          status_in: [CURRENT, REPEATING]
          sort: [UPDATED_TIME_DESC]
        ) {
          id
          status
          score
          progress
          updatedAt
          user {
            id
            name
            avatar {
              large
              medium
            }
            mediaListOptions {
              scoreFormat
            }
          }
          media {
            ${AniListFragments.mediaSummaryFields}
          }
        }
      }
    }
  ''';

  static const String followingOnMediaQuery = '''
    query (\$mediaId: Int!, \$page: Int, \$perPage: Int) {
      Page(page: \$page, perPage: \$perPage) {
        mediaList(
          mediaId: \$mediaId
          isFollowing: true
          sort: [UPDATED_TIME_DESC]
        ) {
          id
          status
          score
          progress
          updatedAt
          user {
            id
            name
            avatar {
              large
              medium
            }
            mediaListOptions {
              scoreFormat
            }
          }
        }
      }
    }
  ''';
}
