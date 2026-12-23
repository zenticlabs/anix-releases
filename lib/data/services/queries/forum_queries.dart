/// Threads of AniList's forum.
abstract final class ForumQueries {
  /// `isBlocked` and `isLiked` are the viewer's: these reads are not `publicData`.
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

  static const String _threadFields =
      '''
          id
          title
          body(asHtml: true)
          replyCount
          isLiked
          likeCount
          createdAt
          repliedAt
          siteUrl
          mediaCategories {
            id
            isAdult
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
    query (\$threadId: Int, \$page: Int, \$perPage: Int) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          currentPage
          hasNextPage
        }
        threadComments(threadId: \$threadId, sort: [ID]) {
          $_commentFields
        }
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
