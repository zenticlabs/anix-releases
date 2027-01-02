import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/features/forum/view_models/forum_threads_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_forum_repository.dart';

void main() {
  test('adds pages, starts over with another order', () async {
    final repository = FakeForumRepository();
    final viewModel = ForumThreadsViewModel(repository: repository, mediaId: 1);
    addTearDown(viewModel.dispose);

    await viewModel.load();
    await viewModel.loadMore(auto: true);
    expect(viewModel.items.map((thread) => thread.id), [1, 2]);

    await viewModel.setSort(ForumThreadSort.mostReplied);
    expect(viewModel.items.map((thread) => thread.id), [21]);
    expect(repository.asked.last, (ForumThreadSort.mostReplied, 1));
  });

  test('without a title it is of every episode', () async {
    final repository = FakeForumRepository()..threads = [releaseThread(1)];
    final viewModel = ForumThreadsViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();
    expect(viewModel.items.single.id, 1);
    expect(repository.searched.single.category, ForumCategory.releases);
  });
}
