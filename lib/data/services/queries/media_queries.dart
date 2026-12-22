/// Media catalogue, list entries, airing schedule and characters.
///
/// Verified against AniList GraphQL API v2. Shared selections live in
/// `AniListFragments`; queries interpolate them as `${AniListFragments.x}`.
library;

import 'package:anix/data/services/queries/fragments.dart';

abstract final class MediaQueries {
  static const String mediaListCollectionQuery =
      '''
    query (\$userName: String, \$type: MediaType) {
      MediaListCollection(userName: \$userName, type: \$type) {
        lists {
          name
          isCustomList
          entries {
            id
            mediaId
            status
            score
            progress
            progressVolumes
            repeat
            notes
            private
            advancedScores
            startedAt { year month day }
            completedAt { year month day }
            updatedAt
            media {
              ${AniListFragments.mediaSummaryFields}
            }
          }
        }
      }
    }
  ''';

  static const String saveMediaListEntryMutation =
      '''
    mutation (
      \$id: Int,
      \$mediaId: Int,
      \$status: MediaListStatus,
      \$score: Float,
      \$progress: Int,
      \$progressVolumes: Int,
      \$repeat: Int,
      \$notes: String,
      \$private: Boolean,
      \$advancedScores: [Float],
      \$startedAt: FuzzyDateInput,
      \$completedAt: FuzzyDateInput
    ) {
      SaveMediaListEntry(
        id: \$id,
        mediaId: \$mediaId,
        status: \$status,
        score: \$score,
        progress: \$progress,
        progressVolumes: \$progressVolumes,
        repeat: \$repeat,
        notes: \$notes,
        private: \$private,
        advancedScores: \$advancedScores,
        startedAt: \$startedAt,
        completedAt: \$completedAt
      ) {
        id
        mediaId
        status
        score
        progress
        progressVolumes
        repeat
        notes
        private
        advancedScores
        startedAt { year month day }
        completedAt { year month day }
        updatedAt
        media {
          ${AniListFragments.mediaSummaryFields}
        }
      }
    }
  ''';

  static const String deleteMediaListEntryMutation = '''
    mutation (\$id: Int) {
      DeleteMediaListEntry(id: \$id) {
        deleted
      }
    }
  ''';

  static const String discoverMediaQuery =
      '''
    query (
      \$page: Int,
      \$perPage: Int,
      \$type: MediaType,
      \$search: String,
      \$genreIn: [String],
      \$genreNotIn: [String],
      \$formatIn: [MediaFormat],
      \$status: MediaStatus,
      \$season: MediaSeason,
      \$seasonYear: Int,
      \$startDateGreater: FuzzyDateInt,
      \$startDateLesser: FuzzyDateInt,
      \$sort: [MediaSort],
      \$isAdult: Boolean
    ) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          currentPage
          hasNextPage
          lastPage
        }
        media(
          type: \$type,
          search: \$search,
          genre_in: \$genreIn,
          genre_not_in: \$genreNotIn,
          format_in: \$formatIn,
          status: \$status,
          season: \$season,
          seasonYear: \$seasonYear,
          startDate_greater: \$startDateGreater,
          startDate_lesser: \$startDateLesser,
          sort: \$sort,
          isAdult: \$isAdult
        ) {
          ${AniListFragments.mediaSummaryFields}
        }
      }
    }
  ''';

  /// Few, light results for the suggestions under the search field: just
  /// enough to show a row and open the detail screen. A `Page` holds one
  /// list, so characters come in a second, aliased one (2 points).
  static const String searchSuggestionsQuery = '''
    query (\$search: String, \$type: MediaType, \$perPage: Int, \$characterCount: Int, \$isAdult: Boolean) {
      characters: Page(page: 1, perPage: \$characterCount) {
        characters(search: \$search, sort: [SEARCH_MATCH]) {
          id
          siteUrl
          name {
            full
            userPreferred
          }
          image {
            medium
          }
          media(page: 1, perPage: 1, sort: [POPULARITY_DESC]) {
            nodes {
              isAdult
              title {
                userPreferred
              }
            }
          }
        }
      }
      Page(page: 1, perPage: \$perPage) {
        media(search: \$search, type: \$type, sort: [SEARCH_MATCH], isAdult: \$isAdult) {
          id
          type
          format
          status
          episodes
          chapters
          seasonYear
          startDate {
            year
          }
          title {
            userPreferred
            romaji
            english
            native
          }
          coverImage {
            large
            color
          }
        }
      }
    }
  ''';

  /// Next episodes (soonest first) of the given titles, for new-episode
  /// alerts: one request covers every title the user is watching.
  static const String upcomingEpisodesQuery = '''
    query (\$ids: [Int], \$perPage: Int) {
      Page(page: 1, perPage: \$perPage) {
        airingSchedules(mediaId_in: \$ids, notYetAired: true, sort: TIME) {
          episode
          airingAt
          media {
            id
            title {
              userPreferred
              romaji
              english
            }
          }
        }
      }
    }
  ''';

  static const String airingScheduleQuery =
      '''
    query (\$page: Int, \$perPage: Int, \$airingAtGreater: Int, \$airingAtLesser: Int) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          hasNextPage
        }
        airingSchedules(
          airingAt_greater: \$airingAtGreater,
          airingAt_lesser: \$airingAtLesser,
          sort: [TIME]
        ) {
          episode
          airingAt
          media {
            ${AniListFragments.mediaSummaryFields}
          }
        }
      }
    }
  ''';

  /// `isFavourite` is the viewer's: `MediaRepository.setFavourite` drops the
  /// cached answer.
  static const String mediaDetailQuery =
      '''
    query (\$id: Int) {
      Media(id: \$id) {
        ${AniListFragments.mediaSummaryFields}
        isFavourite
        externalLinks {
          url
          site
          type
          language
          notes
          color
          icon
          isDisabled
        }
        description(asHtml: false)
        studios(isMain: true) {
          nodes {
            id
            name
          }
        }
        trailer {
          id
          site
        }
        characters(page: 1, perPage: 16, sort: [ROLE, RELEVANCE]) {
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
            voiceActors(language: JAPANESE, sort: [RELEVANCE]) {
              id
              name {
                full
                userPreferred
              }
            }
          }
        }
        staff(page: 1, perPage: 10, sort: [RELEVANCE]) {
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
        }
        relations {
          edges {
            relationType
            node {
              ${AniListFragments.mediaSummaryFields}
            }
          }
        }
        recommendations(page: 1, perPage: 10, sort: [RATING_DESC]) {
          nodes {
            mediaRecommendation {
              ${AniListFragments.mediaSummaryFields}
            }
          }
        }
      }
    }
  ''';

  static const String isFavouriteQuery = '''
    query (\$id: Int) {
      Media(id: \$id) {
        id
        isFavourite
      }
    }
  ''';

  /// Send one of the two ids.
  static const String toggleFavouriteMutation = '''
    mutation (\$animeId: Int, \$mangaId: Int) {
      ToggleFavourite(animeId: \$animeId, mangaId: \$mangaId) {
        anime(page: 1, perPage: 1) {
          nodes {
            id
          }
        }
      }
    }
  ''';

  /// What AniList users recommend to fans of one title, best rated first.
  static const String recommendationsQuery =
      '''
    query (\$id: Int, \$perPage: Int) {
      Media(id: \$id) {
        id
        recommendations(page: 1, perPage: \$perPage, sort: [RATING_DESC]) {
          nodes {
            mediaRecommendation {
              ${AniListFragments.mediaSummaryFields}
            }
          }
        }
      }
    }
  ''';

  static const String characterDetailQuery =
      '''
    query (\$id: Int!) {
      Character(id: \$id) {
        id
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
        description(asHtml: false)
        media(page: 1, perPage: 8, sort: [POPULARITY_DESC]) {
          nodes {
            ${AniListFragments.mediaSummaryFields}
          }
        }
      }
    }
  ''';
}
