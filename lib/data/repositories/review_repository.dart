import 'dart:async';

import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/media_queries.dart';
import 'package:anix/data/services/queries/review_queries.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/media_review.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// Reviews people wrote of a title on AniList.
class ReviewRepository {
  ReviewRepository({required AniListGraphqlService graphqlService})
    : _graphql = graphqlService;

  final AniListGraphqlService _graphql;
  final _changes = StreamController<MediaReview>.broadcast();

  /// Reviews the viewer voted on, once AniList accepted it.
  Stream<MediaReview> get changes => _changes.stream;

  Future<MediaReviewPage> getMediaReviews(
    int mediaId, {
    required ReviewSort sort,
    int page = 1,
    int perPage = 20,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    final data = await _graphql.query(
      ReviewQueries.mediaReviewsQuery,
      variables: {
        'mediaId': mediaId,
        'page': page,
        'perPage': perPage,
        'sort': [sort.apiValue],
      },
      cacheTtl: const Duration(minutes: 5),
      forceRefresh: forceRefresh,
      optional: optional,
    );
    return MediaReviewPage.fromJson(
      data['Page'],
      field: 'reviews',
      page: page,
      parse: MediaReview.tryParse,
    );
  }

  /// The whole review, with its text and the viewer's vote.
  Future<MediaReview> getReview(int id, {bool forceRefresh = false}) async {
    final data = await _graphql.query(
      ReviewQueries.reviewQuery,
      variables: {'id': id},
      cacheTtl: const Duration(minutes: 5),
      forceRefresh: forceRefresh,
    );
    return MediaReview.tryParse(data.object('Review')) ??
        (throw const AniListException(AniListErrorCode.requestFailed));
  }

  /// Votes on [review], of the title [mediaId], and gives it back with the
  /// numbers AniList has now.
  Future<MediaReview> vote(
    MediaReview review,
    ReviewVote vote, {
    required int mediaId,
  }) async {
    final data = await _graphql.query(
      ReviewQueries.rateReviewMutation,
      variables: {'id': review.id, 'rating': vote.apiValue},
    );
    final saved = data.objectOrNull('RateReview');
    if (saved == null) {
      throw const AniListException(AniListErrorCode.requestFailed);
    }
    final updated = review.withNumbers(
      likes: saved.integer('rating'),
      votes: saved.integer('ratingAmount'),
      vote: ReviewVote.fromApi(saved.textOrNull('userRating')),
    );
    _graphql
      ..invalidateCache()
      ..dropCached(MediaQueries.mediaDetailQuery, variables: {'id': mediaId});
    _changes.add(updated);
    return updated;
  }
}
