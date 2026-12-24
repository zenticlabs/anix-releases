import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/features/discover/view_models/studio_titles_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_credit_repository.dart';

void main() {
  test('another order starts over from the first page', () async {
    final repository = FakeCreditRepository();
    final viewModel = StudioTitlesViewModel(
      repository: repository,
      studio: const MediaStudio(id: 11, name: 'MADHOUSE'),
    );
    await viewModel.load();
    await viewModel.loadMore();
    expect(viewModel.items, hasLength(2));

    await viewModel.setSort(StudioSort.score);
    expect(viewModel.items.single.title.userPreferred, 'SCORE_DESC 1');
    await viewModel.setSort(StudioSort.score);
    expect(repository.asked, [
      ('POPULARITY_DESC', 1),
      ('POPULARITY_DESC', 2),
      ('SCORE_DESC', 1),
    ]);
    viewModel.dispose();
  });
}
