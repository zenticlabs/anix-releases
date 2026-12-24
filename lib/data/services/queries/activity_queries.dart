/// Feed activities, status posts, likes, subscriptions and replies.
///
/// Verified against AniList GraphQL API v2. Shared selections live in
/// `AniListFragments`; queries interpolate them as `${AniListFragments.x}`.
library;

import 'package:anix/data/services/queries/fragments.dart';

abstract final class ActivityQueries {
  static const String followingFeedActivitiesQuery =
      '''
    query (\$page: Int, \$perPage: Int, \$typeIn: [ActivityType], \$userIdNot: Int) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          hasNextPage
          currentPage
        }
        activities(isFollowing: true, type_in: \$typeIn, userId_not: \$userIdNot, sort: [ID_DESC]) {
          ${AniListFragments.feedActivityFields}
        }
      }
    }
  ''';

  static const String userFeedActivitiesQuery =
      '''
    query (\$userId: Int!, \$page: Int, \$perPage: Int, \$typeIn: [ActivityType]) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          hasNextPage
          currentPage
        }
        activities(userId: \$userId, type_in: \$typeIn, sort: [ID_DESC]) {
          ${AniListFragments.feedActivityFields}
        }
      }
    }
  ''';

  /// Who updated one of these titles last, whether followed or not.
  static const String titleUpdatesQuery = '''
    query (\$mediaIds: [Int], \$perPage: Int) {
      Page(page: 1, perPage: \$perPage) {
        activities(mediaId_in: \$mediaIds, type_in: [ANIME_LIST, MANGA_LIST], sort: [ID_DESC]) {
          ... on ListActivity {
            user {
              id
              name
              isFollowing
              isBlocked
              avatar {
                large
                medium
              }
            }
            media {
              id
              type
              isAdult
              title {
                romaji
                english
                native
                userPreferred
              }
            }
          }
        }
      }
    }
  ''';

  static const String activityByIdQuery =
      '''
    query (\$id: Int!) {
      Activity(id: \$id) {
        ${AniListFragments.feedActivityFields}
      }
    }
  ''';

  static const String toggleActivityLikeMutation = '''
    mutation (\$id: Int!) {
      ToggleLikeV2(id: \$id, type: ACTIVITY) {
        ... on ListActivity {
          id
          isLiked
          likeCount
        }
        ... on TextActivity {
          id
          isLiked
          likeCount
        }
      }
    }
  ''';

  static const String toggleActivitySubscriptionMutation = '''
    mutation (\$activityId: Int, \$subscribe: Boolean) {
      ToggleActivitySubscription(activityId: \$activityId, subscribe: \$subscribe) {
        ... on ListActivity {
          id
          isSubscribed
        }
        ... on TextActivity {
          id
          isSubscribed
        }
      }
    }
  ''';

  static const String saveTextActivityMutation = '''
    mutation (\$text: String) {
      SaveTextActivity(text: \$text) {
        __typename
        id
        text(asHtml: true)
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
    }
  ''';

  static const String deleteActivityMutation = '''
    mutation (\$id: Int) {
      DeleteActivity(id: \$id) {
        deleted
      }
    }
  ''';

  static const String activityRepliesQuery =
      '''
    query (\$activityId: Int!, \$page: Int, \$perPage: Int) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          currentPage
          hasNextPage
        }
        activityReplies(activityId: \$activityId) {
          ${AniListFragments.activityReplyFields}
        }
      }
    }
  ''';

  static const String saveActivityReplyMutation =
      '''
    mutation (\$activityId: Int!, \$text: String!) {
      SaveActivityReply(activityId: \$activityId, text: \$text) {
        ${AniListFragments.activityReplyFields}
      }
    }
  ''';

  static const String deleteActivityReplyMutation = '''
    mutation (\$id: Int!) {
      DeleteActivityReply(id: \$id) {
        deleted
      }
    }
  ''';

  static const String toggleActivityReplyLikeMutation = '''
    mutation (\$id: Int!) {
      ToggleLikeV2(id: \$id, type: ACTIVITY_REPLY) {
        ... on ActivityReply {
          id
          isLiked
          likeCount
        }
      }
    }
  ''';
}
