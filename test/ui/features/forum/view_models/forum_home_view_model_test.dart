import 'package:anix/data/repositories/feed_preferences_repository.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_page.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_forum_repository.dart';

void main() {
  final title = Media.fromJson(const {
    'id': 7,
    'bannerImage': 'https://i.example/b.png',
  });

  test('coming back soon asks nothing again', () async {
    final repository = FakeForumRepository()..threads = [listedThread(1)];
    final viewModel = ForumHomeViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.refreshIfStale();
    await viewModel.refreshIfStale();
    expect(repository.searched, hasLength(1));
  });

  test('the top stays while the list is filtered', () async {
    final repository = FakeForumRepository()
      ..threads = [listedThread(1, media: title)];
    final viewModel = ForumHomeViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();
    expect(viewModel.front.busiest.single.id, 1);

    repository.threads = [listedThread(2)];
    await viewModel.show(
      sort: ForumThreadSort.newest,
      category: ForumCategory.manga,
    );
    await viewModel.searchFor(' calm ');
    await viewModel.searchFor('calm');
    expect(repository.searched.skip(1), [
      (sort: ForumThreadSort.newest, category: ForumCategory.manga, search: ''),
      (
        sort: ForumThreadSort.newest,
        category: ForumCategory.manga,
        search: 'calm',
      ),
    ]);
    expect(viewModel.items.single.id, 2);
    expect(viewModel.front.busiest.single.id, 1);
  });

  test('opens with what it showed last time, offline too', () async {
    final repository = FakeForumRepository()
      ..saved = [listedThread(3)]
      ..error = const AniListException(AniListErrorCode.offline);
    final viewModel = ForumHomeViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.refreshIfStale();
    await pumpEventQueue();
    expect(viewModel.items.single.id, 3);
    expect(viewModel.error, isNotNull);
  });

  test('remembers which page the tab was on', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = FeedPreferencesRepository(
      storage: AuthStorageService(),
    );
    ForumHomeViewModel create() {
      final viewModel = ForumHomeViewModel(
        repository: FakeForumRepository(),
        preferences: preferences,
      );
      addTearDown(viewModel.dispose);
      return viewModel;
    }

    final first = create();
    await first.restore();
    expect(first.isOpen, isFalse);
    first.open(SocialPage.aniXForum);
    await pumpEventQueue();
    final second = create();
    await second.restore(hasAniXForum: true);
    expect(second.page, SocialPage.aniXForum);
    expect(second.lastForum, SocialPage.aniXForum);

    // A build without AniX's forum shows AniList's in its place.
    final without = create();
    await without.restore();
    expect(without.page, SocialPage.aniListForum);

    second.open(SocialPage.feed);
    expect(second.lastForum, SocialPage.aniXForum);
    await pumpEventQueue();
    final third = create();
    await third.restore(hasAniXForum: true);
    expect(third.isOpen, isFalse);
  });
}
