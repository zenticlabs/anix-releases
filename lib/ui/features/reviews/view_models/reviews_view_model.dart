import 'dart:async';

import 'package:anix/data/repositories/review_repository.dart';
import 'package:anix/domain/models/media_review.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';

/// Every review of a title, page by page.
class ReviewsViewModel extends PagedViewModel<MediaReview> {
  ReviewsViewModel({required this._repository, required this._mediaId}) {
    _changes = _repository.changes.listen(
      (review) => updateItems(review.updatedIn),
    );
  }

  final ReviewRepository _repository;
  final int _mediaId;
  late final StreamSubscription<MediaReview> _changes;

  ReviewSort _sort = ReviewSort.mostLiked;
  ReviewSort get sort => _sort;

  Future<void> setSort(ReviewSort sort) async {
    if (sort == _sort) return;
    _sort = sort;
    await startOver();
  }

  @override
  Future<MediaReviewPage> fetchPage(
    int page, {
    required bool forceRefresh,
    required bool optional,
  }) => _repository.getMediaReviews(
    _mediaId,
    sort: _sort,
    page: page,
    forceRefresh: forceRefresh,
    optional: optional,
  );

  @override
  int idOf(MediaReview item) => item.id;

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }
}
