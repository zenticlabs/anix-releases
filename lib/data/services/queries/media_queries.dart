/// Media catalogue, list entries and airing schedule.
///
/// Verified against AniList GraphQL API v2. Shared selections live in
/// `AniListFragments`; queries interpolate them as `${AniListFragments.x}`.
library;

import 'package:anix/data/services/queries/credit_queries.dart';
import 'package:anix/data/services/queries/fragments.dart';
import 'package:anix/data/services/queries/review_queries.dart';

abstract final class MediaQueries {
  /// What a saved list entry answers with.
  static const String _savedEntryFields =
      '''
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
    createdAt
    media {
      ${AniListFragments.mediaSummaryFields}
      popularity
    }
  ''';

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
            createdAt
            media {
              ${AniListFragments.mediaSummaryFields}
              popularity
            }
          }
        }
      }
    }
  ''';

  /// [mediaListCollectionQuery] for another person's list, which also needs
  /// the system they score in; it costs nothing more.
  static final String personListQuery = mediaListCollectionQuery.replaceFirst(
    'lists {',
    'user { mediaListOptions { scoreFormat } }\n        lists {',
  );

  /// What each title of a list follows or is followed by, kept apart from
  /// the list itself: only the grouping by series needs it. One point.
  static const String seriesLinksQuery = '''
    query (\$userName: String, \$type: MediaType) {
      MediaListCollection(userName: \$userName, type: \$type) {
        lists {
          entries {
            mediaId
            media {
              relations {
                edges {
                  relationType(version: 2)
                  node {
                    id
                    type
                    format
                    status
                    episodes
                    seasonYear
                    startDate { year month day }
                    isAdult
                    title { userPreferred romaji english native }
                    coverImage { extraLarge large color }
                  }
                }
              }
            }
          }
        }
      }
    }
  ''';

  /// The tags of each title of a list, kept apart from the list itself (they
  /// would double its size): only its filters need them. One point.
  static const String listTagsQuery = '''
    query (\$userName: String, \$type: MediaType) {
      MediaListCollection(userName: \$userName, type: \$type) {
        lists {
          entries {
            mediaId
            media {
              tags {
                name
                rank
                isMediaSpoiler
                isGeneralSpoiler
                isAdult
              }
            }
          }
        }
      }
    }
  ''';

  /// Every tag there is. One point.
  static const String tagCollectionQuery = '''
    query {
      MediaTagCollection {
        name
        isAdult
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
        $_savedEntryFields
      }
    }
  ''';

  /// Several entries at once, all to the same values, for 1 point.
  static const String updateMediaListEntriesMutation =
      '''
    mutation (
      \$ids: [Int],
      \$status: MediaListStatus,
      \$completedAt: FuzzyDateInput
    ) {
      UpdateMediaListEntries(
        ids: \$ids,
        status: \$status,
        completedAt: \$completedAt
      ) {
        $_savedEntryFields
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
      \$tagIn: [String],
      \$tagNotIn: [String],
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
        }
        media(
          type: \$type,
          search: \$search,
          genre_in: \$genreIn,
          genre_not_in: \$genreNotIn,
          tag_in: \$tagIn,
          tag_not_in: \$tagNotIn,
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

  /// Trending anime with their leading characters' pictures, for the opening
  /// screen (nested, so still 1 point).
  static const String trendingTitlesQuery =
      '''
    query (\$perPage: Int, \$isAdult: Boolean) {
      Page(page: 1, perPage: \$perPage) {
        media(type: ANIME, sort: [TRENDING_DESC], isAdult: \$isAdult) {
          ${AniListFragments.mediaSummaryFields}
          characters(page: 1, perPage: 4, sort: [ROLE, RELEVANCE, ID]) {
            nodes {
              image {
                large
                medium
              }
            }
          }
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
        popularity
        favourites
        tags {
          name
          rank
          isMediaSpoiler
          isGeneralSpoiler
          isAdult
        }
        rankings {
          rank
          type
          allTime
          season
          year
        }
        stats {
          scoreDistribution {
            score
            amount
          }
          statusDistribution {
            status
            amount
          }
        }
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
        endDate {
          year
          month
          day
        }
        studios {
          edges {
            isMain
            node {
              id
              name
              isAnimationStudio
            }
          }
        }
        trailer {
          id
          site
        }
        characters(page: 1, perPage: 18, sort: [ROLE, RELEVANCE, ID]) {
          ${CreditQueries.characterEdges}
        }
        staff(page: 1, perPage: 10, sort: [RELEVANCE, ID]) {
          ${CreditQueries.staffEdges}
        }
        relations {
          edges {
            relationType(version: 2)
            node {
              ${AniListFragments.mediaSummaryFields}
            }
          }
        }
        reviews(page: 1, perPage: 3, sort: [RATING_DESC]) {
          pageInfo {
            hasNextPage
          }
          nodes {
            ${ReviewQueries.summaryFields}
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
}
