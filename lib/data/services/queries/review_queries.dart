/// Reviews of a title.
abstract final class ReviewQueries {
  /// A review in a list: all but its text, which can be very long.
  static const String summaryFields = '''
    id
    summary
    score
    rating
    ratingAmount
    createdAt
    siteUrl
    user {
      id
      name
      avatar {
        large
        medium
      }
    }
  ''';

  static const String mediaReviewsQuery =
      '''
    query (\$mediaId: Int, \$page: Int, \$perPage: Int, \$sort: [ReviewSort]) {
      Page(page: \$page, perPage: \$perPage) {
        pageInfo {
          currentPage
          hasNextPage
        }
        reviews(mediaId: \$mediaId, sort: \$sort) {
          $summaryFields
        }
      }
    }
  ''';

  static const String reviewQuery =
      '''
    query (\$id: Int) {
      Review(id: \$id) {
        $summaryFields
        userRating
        body(asHtml: true)
      }
    }
  ''';

  static const String rateReviewMutation = '''
    mutation (\$id: Int, \$rating: ReviewRating) {
      RateReview(reviewId: \$id, rating: \$rating) {
        id
        rating
        ratingAmount
        userRating
      }
    }
  ''';
}
