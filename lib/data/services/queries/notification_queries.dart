/// Notifications, unread count and notification preferences.
///
/// Verified against AniList GraphQL API v2. Shared selections live in
/// `AniListFragments`; queries interpolate them as `${AniListFragments.x}`.
library;

import 'package:anix/data/services/queries/fragments.dart';

abstract final class NotificationQueries {
  static const String unreadNotificationCountQuery = '''
    query {
      Viewer {
        id
        unreadNotificationCount
      }
    }
  ''';

  static const String notificationsQuery =
      '''
    query (\$page: Int, \$perPage: Int, \$typeIn: [NotificationType], \$resetNotificationCount: Boolean) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          currentPage
          hasNextPage
        }
        notifications(type_in: \$typeIn, resetNotificationCount: \$resetNotificationCount) {
          __typename
          ... on AiringNotification {
            id
            type
            episode
            contexts
            createdAt
            media {
              ${AniListFragments.notificationMediaFields}
            }
          }
          ... on FollowingNotification {
            id
            type
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on FollowRequestNotification {
            id
            type
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on FollowRequestAcceptedNotification {
            id
            type
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on ActivityMessageNotification {
            id
            type
            activityId
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on ActivityMentionNotification {
            id
            type
            activityId
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on ActivityReplyNotification {
            id
            type
            activityId
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on ActivityReplySubscribedNotification {
            id
            type
            activityId
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on ActivityLikeNotification {
            id
            type
            activityId
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on ActivityReplyLikeNotification {
            id
            type
            activityId
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on RelatedMediaAdditionNotification {
            id
            type
            context
            createdAt
            media {
              isAdult
              ${AniListFragments.notificationMediaFields}
            }
          }
          ... on MediaDataChangeNotification {
            id
            type
            context
            reason
            createdAt
            media {
              isAdult
              ${AniListFragments.notificationMediaFields}
            }
          }
          ... on MediaMergeNotification {
            id
            type
            context
            reason
            createdAt
            media {
              isAdult
              ${AniListFragments.notificationMediaFields}
            }
          }
          ... on MediaDeletionNotification {
            id
            type
            context
            reason
            deletedMediaTitle
            createdAt
          }
          ... on ThreadCommentMentionNotification {
            id
            type
            commentId
            thread {
              id
            }
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on ThreadCommentReplyNotification {
            id
            type
            commentId
            thread {
              id
            }
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on ThreadCommentSubscribedNotification {
            id
            type
            commentId
            thread {
              id
            }
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on ThreadCommentLikeNotification {
            id
            type
            commentId
            thread {
              id
            }
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
          ... on ThreadLikeNotification {
            id
            type
            threadId
            context
            createdAt
            user {
              ${AniListFragments.notificationUserFields}
            }
          }
        }
      }
    }
  ''';

  static const String notificationPreferencesQuery = '''
    query {
      Viewer {
        id
        options {
          airingNotifications
          notificationOptions {
            type
            enabled
          }
        }
      }
    }
  ''';

  static const String updateNotificationPreferencesMutation = '''
    mutation (\$airingNotifications: Boolean, \$notificationOptions: [NotificationOptionInput]) {
      UpdateUser(airingNotifications: \$airingNotifications, notificationOptions: \$notificationOptions) {
        id
        options {
          airingNotifications
          notificationOptions {
            type
            enabled
          }
        }
      }
    }
  ''';
}
