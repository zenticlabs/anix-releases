import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/media_review.dart';
import 'package:anix/ui/features/reviews/view_models/reviews_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_review_repository.dart';

void main() {
  test('adds pages, starts over with another order', () async {
    final repository = FakeReviewRepository();
    final viewModel = ReviewsViewModel(repository: repository, mediaId: 1);
    addTearDown(viewModel.dispose);

    await viewModel.load();
    await viewModel.loadMore(auto: true);
    await viewModel.loadMore(auto: true);
    expect(viewModel.items.map((r) => r.id), [1, 2]);
    expect(viewModel.hasNextPage, isFalse);

    await viewModel.setSort(ReviewSort.newest);
    expect(viewModel.items.map((r) => r.id), [11]);
    expect(repository.asked, [
      (ReviewSort.mostLiked, 1),
      (ReviewSort.mostLiked, 2),
      (ReviewSort.newest, 1),
    ]);
  });

  test(
    'scrolling does not ask again after an error or without quota',
    () async {
      final repository = FakeReviewRepository();
      final viewModel = ReviewsViewModel(repository: repository, mediaId: 1);
      addTearDown(viewModel.dispose);
      await viewModel.load();

      repository.error = const AniListException(AniListErrorCode.rateLimited);
      await viewModel.loadMore(auto: true);
      await viewModel.loadMore(auto: true);
      expect(viewModel.error, isNull);
      expect(repository.asked, hasLength(2));

      repository.error = const AniListException(AniListErrorCode.offline);
      await viewModel.loadMore();
      await viewModel.loadMore(auto: true);
      expect(viewModel.error, isNotNull);
      expect(repository.asked, hasLength(3));
      expect(viewModel.items, hasLength(1));
    },
  );
}
