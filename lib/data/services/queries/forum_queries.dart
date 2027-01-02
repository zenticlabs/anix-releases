/// Threads of AniList's forum.
abstract final class ForumQueries {
  /// `isBlocked`, `isLiked` and `isSubscribed` are the viewer's: these reads are not `publicData`.
  static const String _userFields = '''
          user {
            id
            name
            isBlocked
            avatar {
              large
              medium
            }
          }
  ''';

  /// The lists bring the posts too: a card shows how each begins, and a tap
  /// opens it without another request.
  static const String _threadFields =
      '''
          body(asHtml: true)
          id
          title
          replyCount
          isLiked
          isSubscribed
          isLocked
          likeCount
          createdAt
          repliedAt
          siteUrl
          replyUser {
            id
            name
            avatar {
              large
              medium
            }
          }
          categories {
            id
          }
          mediaCategories {
            id
            type
            format
            isAdult
            bannerImage
            coverImage {
              large
              extraLarge
              color
            }
          }
          $_userFields
  ''';

  /// `childComments` brings every answer, however deep, with these fields.
  static const String _commentFields =
      '''
          id
          comment(asHtml: true)
          isLiked
          likeCount
          createdAt
          childComments
          $_userFields
  ''';

  /// The whole forum. A variable left out filters nothing.
  static const String threadsQuery =
      '''
    query (\$categoryId: Int, \$search: String, \$subscribed: Boolean, \$page: Int, \$perPage: Int, \$sort: [ThreadSort]) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          currentPage
          hasNextPage
        }
        threads(categoryId: \$categoryId, search: \$search, subscribed: \$subscribed, sort: \$sort) {
          $_threadFields
        }
      }
    }
  ''';

  static const String mediaThreadsQuery =
      '''
    query (\$mediaId: Int, \$page: Int, \$perPage: Int, \$sort: [ThreadSort]) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          currentPage
          hasNextPage
        }
        threads(mediaCategoryId: \$mediaId, sort: \$sort) {
          $_threadFields
        }
      }
    }
  ''';

  static const String threadQuery =
      '''
    query (\$id: Int) {
      Thread(id: \$id) {
        $_threadFields
      }
    }
  ''';

  /// The comment of the thread itself that the one with this id is, or
  /// answers, with the whole conversation.
  static const String commentQuery =
      '''
    query (\$id: Int) {
      ThreadComment(id: \$id) {
        $_commentFields
      }
    }
  ''';

  static const String threadCommentsQuery =
      '''
    query (\$threadId: Int, \$page: Int, \$perPage: Int, \$sort: [ThreadCommentSort]) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          currentPage
          hasNextPage
        }
        threadComments(threadId: \$threadId, sort: \$sort) {
          $_commentFields
        }
      }
    }
  ''';

  /// Without `parentId` it answers the thread itself.
  static const String saveCommentMutation =
      '''
    mutation (\$threadId: Int, \$parentId: Int, \$comment: String) {
      SaveThreadComment(threadId: \$threadId, parentCommentId: \$parentId, comment: \$comment) {
        $_commentFields
      }
    }
  ''';

  static const String deleteCommentMutation = r'''
    mutation ($id: Int) {
      DeleteThreadComment(id: $id) {
        deleted
      }
    }
  ''';

  /// How AniList would show a text.
  static const String previewQuery = r'''
    query ($text: String!) {
      Markdown(markdown: $text) {
        html
      }
    }
  ''';

  static const String toggleFollowMutation = r'''
    mutation ($id: Int, $subscribe: Boolean) {
      ToggleThreadSubscription(threadId: $id, subscribe: $subscribe) {
        id
        isSubscribed
      }
    }
  ''';

  /// `type` is `THREAD` or `THREAD_COMMENT`.
  static const String toggleLikeMutation = r'''
    mutation ($id: Int, $type: LikeableType) {
      ToggleLikeV2(id: $id, type: $type) {
        ... on Thread {
          id
          isLiked
          likeCount
        }
        ... on ThreadComment {
          id
          isLiked
          likeCount
        }
      }
    }
  ''';
}
