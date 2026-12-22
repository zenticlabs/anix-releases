/// Reusable GraphQL selection sets shared by the `*Queries` classes, which
/// interpolate them as `${AniListFragments.x}`.
library;

abstract final class AniListFragments {
  static const String mediaSummaryFields = '''
    id
    type
    format
    source
    status
    episodes
    chapters
    volumes
    duration
    season
    seasonYear
    startDate {
      year
      month
      day
    }
    averageScore
    genres
    isAdult
    siteUrl
    title {
      userPreferred
      romaji
      english
      native
    }
    coverImage {
      extraLarge
      large
      color
    }
    bannerImage
    nextAiringEpisode {
      episode
      airingAt
    }
  ''';

  static const String userStatisticsFields = '''
    anime {
      count
      meanScore
      minutesWatched
      episodesWatched
      genres(limit: 10, sort: COUNT_DESC) {
        genre
        count
        meanScore
        minutesWatched
      }
      scores {
        score
        count
        minutesWatched
      }
      formats(sort: COUNT_DESC) {
        format
        count
        meanScore
        minutesWatched
      }
      statuses {
        status
        count
        meanScore
        minutesWatched
      }
      releaseYears(sort: COUNT_DESC) {
        releaseYear
        count
        meanScore
        minutesWatched
      }
      studios(limit: 20, sort: COUNT_DESC) {
        count
        meanScore
        studio {
          id
          name
          isAnimationStudio
        }
      }
    }
    manga {
      count
      meanScore
      chaptersRead
      volumesRead
      genres(limit: 10, sort: COUNT_DESC) {
        genre
        count
        meanScore
        chaptersRead
      }
      scores {
        score
        count
        chaptersRead
      }
      formats(sort: COUNT_DESC) {
        format
        count
        meanScore
        chaptersRead
      }
      statuses {
        status
        count
        meanScore
        chaptersRead
      }
      releaseYears(sort: COUNT_DESC) {
        releaseYear
        count
        meanScore
        chaptersRead
      }
    }
  ''';

  static const String feedActivityFields =
      '''
    __typename
    ... on ListActivity {
      id
      status
      progress
      createdAt
      likeCount
      isLiked
      isSubscribed
      replyCount
      user {
        id
        name
        avatar {
          large
          medium
        }
      }
      media {
        ${AniListFragments.mediaSummaryFields}
      }
    }
    ... on TextActivity {
      id
      text(asHtml: false)
      createdAt
      likeCount
      isLiked
      isSubscribed
      replyCount
      user {
        id
        name
        avatar {
          large
          medium
        }
      }
    }
  ''';

  static const String activityReplyFields = '''
    id
    activityId
    text(asHtml: false)
    createdAt
    likeCount
    isLiked
    user {
      id
      name
      avatar {
        large
        medium
      }
    }
  ''';

  static const String notificationUserFields = '''
    id
    name
    avatar {
      medium
    }
  ''';

  static const String notificationMediaFields = '''
    id
    type
    title {
      userPreferred
    }
    coverImage {
      large
      medium
      color
    }
  ''';
}
