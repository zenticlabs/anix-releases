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
    'coverImage': {'large': 'https://i.example/b.png'},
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
      ..threads = [releaseThread(1, media: title)];
    final viewModel = ForumHomeViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();
    expect(viewModel.front.episodes.single.id, 1);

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
    expect(viewModel.front.episodes.single.id, 1);
  });

  test('the episodes leave the list, but not what is searched', () async {
    final repository = FakeForumRepository()
      ..threads = [releaseThread(1, media: title), listedThread(2)];
    final viewModel = ForumHomeViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();
    expect(viewModel.threads.single.id, 2);
    await viewModel.searchFor('work');
    expect([for (final thread in viewModel.threads) thread.id], [1, 2]);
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

  test(
    'has the last visit ready before the first one, asking nothing',
    () async {
      final repository = FakeForumRepository()..saved = [listedThread(3)];
      final viewModel = ForumHomeViewModel(repository: repository);
      addTearDown(viewModel.dispose);
      await viewModel.showSaved();
      expect(viewModel.items.single.id, 3);
      expect(repository.searched, isEmpty);
    },
  );

  test('what is on screen stays in place until asked or left', () async {
    final repository = FakeForumRepository()
      ..saved = [
        releaseThread(1, media: title),
        listedThread(2),
        listedThread(3),
      ]
      ..threads = [
        listedThread(4),
        listedThread(3, title: 'Renamed'),
        listedThread(2),
      ];
    final viewModel = ForumHomeViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.refreshIfStale();
    expect(viewModel.items.map((t) => t.id), [1, 2, 3, 4]);
    expect(viewModel.items[2].title, 'Renamed');
    expect(viewModel.front.episodes.single.id, 1);
    expect(viewModel.hasNews, isTrue);

    viewModel.showNews();
    expect(viewModel.items.map((t) => t.id), [4, 3, 2, 1]);
    expect(viewModel.front.episodes, isEmpty);
    expect(viewModel.hasNews, isFalse);

    // A pull brings the new ones at once.
    repository.threads = [listedThread(5)];
    await viewModel.load(forceRefresh: true);
    expect(viewModel.items.single.id, 5);
    expect(viewModel.hasNews, isFalse);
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

  test('shows only what is followed, without what no longer is', () async {
    final repository = FakeForumRepository()
      ..threads = [listedThread(1), listedThread(2)];
    final viewModel = ForumHomeViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.show(
      sort: ForumThreadSort.recent,
      category: null,
      onlyFollowed: true,
    );
    expect(repository.askedFollowed, [true]);
    expect((viewModel.isFiltered, viewModel.filterCount), (true, 1));

    await repository.setFollowed(1, isFollowed: false);
    await pumpEventQueue();
    expect(viewModel.items.single.id, 2);

    // A new one may be missing: it is asked for when the list comes back.
    await repository.setFollowed(3, isFollowed: true);
    await pumpEventQueue();
    await viewModel.refreshIfStale();
    expect(repository.askedFollowed, [true, true]);
  });
}
