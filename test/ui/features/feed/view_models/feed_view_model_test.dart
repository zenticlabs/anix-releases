import 'dart:async';

import 'package:anix/data/repositories/feed_preferences_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/feed_audience.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/feed_changes.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/sample_entries.dart';

class _OwnActivitiesUserRepository extends FakeUserRepository {
  _OwnActivitiesUserRepository() : super(FakeMediaRepository());

  final deleted = <int>[];
  int? failDeleteId;

  FeedActivityItem _item(int id, String user) => FeedActivityItem(
    id: id,
    kind: FeedActivityKind.text,
    user: SocialUserSummary(id: id, name: user),
    createdAt: 1000 - id,
    likeCount: 0,
    isLiked: false,
    replyCount: 0,
    text: 'post $id',
  );

  @override
  Future<FeedActivitiesPage> getFollowingActivities({
    int page = 1,
    int perPage = 25,
    FeedFilter filter = FeedFilter.all,
    int? excludeUserId,
    bool forceRefresh = false,
    bool optional = false,
  }) async => FeedActivitiesPage(
    items: [_item(1, 'TestUser'), _item(2, 'Alice'), _item(3, 'testuser')],
    hasNextPage: false,
    currentPage: page,
  );

  @override
  Future<void> deleteActivity(int activityId) async {
    if (activityId == failDeleteId) {
      throw const AniListException(AniListErrorCode.deleteActivityFailed);
    }
    deleted.add(activityId);
  }
}

class _PagedUserRepository extends FakeUserRepository {
  _PagedUserRepository() : super(FakeMediaRepository());

  bool quotaShort = false;
  final optionalPages = <int>[];

  @override
  Future<FeedActivitiesPage> getFollowingActivities({
    int page = 1,
    int perPage = 25,
    FeedFilter filter = FeedFilter.all,
    int? excludeUserId,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    if (optional) optionalPages.add(page);
    if (optional && quotaShort) {
      throw const AniListException(AniListErrorCode.rateLimited);
    }
    return FeedActivitiesPage(
      items: [
        FeedActivityItem(
          id: page,
          kind: FeedActivityKind.text,
          user: const SocialUserSummary(id: 2, name: 'Alice'),
          createdAt: 1000 - page,
          likeCount: 0,
          isLiked: false,
          replyCount: 0,
          text: 'post $page',
        ),
      ],
      hasNextPage: true,
      currentPage: page,
    );
  }
}

/// Own activities 9 and 7, a friend's 8 and 5 (5 is past the first page of
/// the mixed list).
class _AudienceUserRepository extends FakeUserRepository {
  _AudienceUserRepository() : super(FakeMediaRepository());

  /// Whether each request left out the viewer.
  final requests = <bool>[];

  bool failNext = false;
  late List<FeedActivityItem> allItems = [
    item(9, 'TestUser'),
    item(8, 'Alice'),
    item(7, 'TestUser'),
  ];

  FeedActivityItem item(int id, String user) => FeedActivityItem(
    id: id,
    kind: FeedActivityKind.text,
    user: SocialUserSummary(id: user == 'Alice' ? 2 : 1, name: user),
    createdAt: id,
    likeCount: 0,
    isLiked: false,
    replyCount: 0,
    text: 'post $id',
  );

  @override
  Future<FeedActivitiesPage> getFollowingActivities({
    int page = 1,
    int perPage = 25,
    FeedFilter filter = FeedFilter.all,
    int? excludeUserId,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    requests.add(excludeUserId != null);
    if (failNext) {
      failNext = false;
      throw const AniListException(AniListErrorCode.rateLimited);
    }
    return FeedActivitiesPage(
      items: excludeUserId != null
          ? [item(8, 'Alice'), item(5, 'Alice')]
          : allItems,
      hasNextPage: false,
      currentPage: page,
    );
  }
}

/// Has a feed saved from an earlier launch; the fresh one waits for [fresh].
class _SavedUserRepository extends FakeUserRepository {
  _SavedUserRepository() : super(FakeMediaRepository());

  final fresh = Completer<FeedActivitiesPage>();

  static const alice = SocialUserSummary(id: 2, name: 'Alice');

  static List<FollowingMediaGroup> groups() => [
    for (var id = 1; id < 9; id++)
      FollowingMediaGroup(
        media: Media(
          id: id,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'Title $id'),
        ),
        entries: const [],
        latestUpdatedAt: 1,
      ),
  ];

  static FeedActivitiesPage page(int id) => FeedActivitiesPage(
    items: [_AudienceUserRepository().item(id, 'Alice')],
    hasNextPage: false,
    currentPage: 1,
  );

  @override
  Future<SocialUsersPage?> savedFollowingUsers(int userId) async =>
      const SocialUsersPage(items: [alice], hasNextPage: false, currentPage: 1);

  @override
  Future<List<FollowingMediaGroup>?> savedFollowingCurrentMedia({
    int? excludeUserId,
    String? excludeUsername,
  }) async => groups();

  @override
  Future<FeedActivitiesPage?> savedFollowingActivities() async => page(1);

  @override
  Future<List<FollowingMediaGroup>> getFollowingCurrentMedia({
    int? excludeUserId,
    String? excludeUsername,
    bool forceRefresh = false,
  }) async => groups();

  @override
  Future<FeedActivitiesPage> getFollowingActivities({
    int page = 1,
    int perPage = 25,
    FeedFilter filter = FeedFilter.all,
    int? excludeUserId,
    bool forceRefresh = false,
    bool optional = false,
  }) => fresh.future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('saved feed', () {
    late _SavedUserRepository repo;
    late FeedViewModel vm;

    setUp(() async {
      final authVm = AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');
      repo = _SavedUserRepository();
      vm = FeedViewModel(
        userRepository: repo,
        mediaRepository: FakeMediaRepository(),
        authViewModel: authVm,
      );
    });

    List<int> watching() => [for (final g in vm.watchingGroups) g.media.id];

    test('shows until the fresh one, which keeps the row in place', () async {
      final load = vm.loadFeed();
      await pumpEventQueue();
      expect(vm.isLoading, isTrue);
      expect(vm.activities.single.id, 1);
      final order = watching();
      final orderId = vm.watchingOrder;

      repo.fresh.complete(_SavedUserRepository.page(2));
      await load;
      expect(vm.activities.single.id, 2);
      expect(watching(), order);
      expect(vm.watchingOrder, orderId);

      await vm.loadFeed(force: true);
      expect(vm.watchingOrder, greaterThan(orderId));
    });

    test('stays when offline, and the tab tries again', () async {
      final load = vm.loadFeed();
      await pumpEventQueue();
      repo.fresh.completeError(
        const AniListException(AniListErrorCode.offline),
      );
      await load;
      expect(vm.activities.single.id, 1);
      expect(vm.error, isNotNull);
      final again = vm.loadFeed();
      expect(vm.isLoading, isTrue);
      await again;
    });
  });

  test(
    'FeedViewModel loads feed in all mode and rolls back failed like',
    () async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final userRepo = FakeUserRepository(FakeMediaRepository());
      final vm = FeedViewModel(
        userRepository: userRepo,
        mediaRepository: FakeMediaRepository(),
        authViewModel: authVm,
      );

      await vm.loadFeed();
      expect(userRepo.lastFilter, FeedFilter.all);
      expect(vm.followingUsers.length, 2);
      expect(vm.watchingGroups.length, 1);
      expect(vm.activities.length, 1);

      final item = vm.activities.first;
      await vm.toggleLike(item);
      expect(vm.activities.first.isLiked, isTrue);
      expect(vm.activities.first.likeCount, 4);

      userRepo.failNextLike = true;
      await expectLater(
        vm.toggleLike(vm.activities.first),
        throwsA(isA<AniListException>()),
      );
      expect(vm.activities.first.isLiked, isTrue);
      expect(vm.activities.first.likeCount, 4);
    },
  );

  test(
    'FeedViewModel loadFeed invalidates stale loadMoreActivities and deduplicates items',
    () async {
      final mediaRepo = RaceFakeMediaRepository();
      final userRepo = RaceFakeUserRepository(mediaRepo);
      final graphql = AniListGraphqlService();
      final authRepo = CountingAuthRepository(
        graphqlService: graphql,
        storageService: AuthStorageService(),
      );
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.initialize();

      final vm = FeedViewModel(
        userRepository: userRepo,
        mediaRepository: FakeMediaRepository(),
        authViewModel: authVm,
      );
      // With one card, the feed goes on to page 2 by itself.
      final page2Completer = Completer<FeedActivitiesPage>();
      userRepo.feedPageCompleter = page2Completer;
      await vm.loadFeed();
      expect(vm.activities.map((a) => a.id), [1]);
      expect(vm.isLoadingMore, isTrue);

      userRepo.feedPageCompleter = Completer()
        ..complete(
          const FeedActivitiesPage(
            items: [],
            hasNextPage: false,
            currentPage: 2,
          ),
        );
      await vm.loadFeed(force: true);
      await pumpEventQueue();
      expect(vm.isLoadingMore, isFalse);

      page2Completer.complete(
        const FeedActivitiesPage(
          items: [
            FeedActivityItem(
              id: 999,
              kind: FeedActivityKind.text,
              user: SocialUserSummary(id: 2, name: 'Old'),
              createdAt: 10,
              likeCount: 0,
              isLiked: false,
              replyCount: 0,
              text: 'stale page 2',
            ),
          ],
          hasNextPage: false,
          currentPage: 2,
        ),
      );
      await pumpEventQueue();
      expect(vm.activities.map((a) => a.id), [1]);

      vm.dispose();
      authVm.dispose();
      graphql.close();
    },
  );

  test('scrolling loads pages with a pause, and skips without quota', () async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    final repo = _PagedUserRepository();
    final vm = FeedViewModel(
      userRepository: repo,
      mediaRepository: FakeMediaRepository(),
      authViewModel: authVm,
    );
    addTearDown(vm.dispose);
    repo.quotaShort = true;
    await vm.loadFeed();
    await pumpEventQueue();
    repo.optionalPages.clear();

    expect(vm.autoLoadMore(), isTrue);
    await pumpEventQueue();
    expect(vm.activities, hasLength(1));
    expect(vm.loadMoreError, isNull);
    expect(vm.hasNextPage, isTrue);

    // Too soon for another one by scrolling; the button still works.
    repo.quotaShort = false;
    expect(vm.autoLoadMore(), isFalse);
    await vm.loadMoreActivities();
    // One card per page here: it stops at the most pages a load may read.
    expect(vm.activities.map((a) => a.id), [1, 2, 3, 4]);
    expect(repo.optionalPages, [2, 3, 4], reason: 'page 2 was the skipped one');
  });

  test('the first load reads on while it has few cards', () async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    final repo = _PagedUserRepository();
    final vm = FeedViewModel(
      userRepository: repo,
      mediaRepository: FakeMediaRepository(),
      authViewModel: authVm,
    );
    addTearDown(vm.dispose);

    await vm.loadFeed();
    expect(vm.isLoadingMore, isTrue);
    await pumpEventQueue();
    expect(vm.isLoadingMore, isFalse);
    expect(repo.optionalPages, [2, 3, 4]);
    expect(vm.groupedActivities, hasLength(4));
  });

  test('friends tab leaves out own activities and keeps both lists', () async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    final repo = _AudienceUserRepository();
    final vm = FeedViewModel(
      userRepository: repo,
      mediaRepository: FakeMediaRepository(),
      authViewModel: authVm,
    );
    addTearDown(vm.dispose);
    List<int> ids() => vm.activities.map((a) => a.id).toList();

    await vm.loadFeed();
    expect(ids(), [9, 8, 7]);

    // What is loaded shows at once, then the friends' own first page.
    final switching = vm.showAudience(const FeedAudience.friends());
    expect(ids(), [8]);
    await switching;
    expect(ids(), [8, 5]);
    expect(repo.requests, [false, true]);

    // A like shows in both tabs, and going back costs no request.
    await vm.toggleLike(vm.activities.first);
    await vm.showAudience(const FeedAudience.everyone());
    expect(ids(), [9, 8, 7]);
    expect(vm.activities[1].isLiked, isTrue);
    await vm.showAudience(const FeedAudience.friends());
    expect(ids(), [8, 5]);
    expect(repo.requests, [false, true]);

    // A refresh keeps the tab and drops the other one.
    await vm.loadFeed(force: true);
    expect(ids(), [8, 5]);
    await vm.showAudience(const FeedAudience.everyone());
    expect(ids(), [9, 8, 7]);
    expect(repo.requests, [false, true, true, false]);
  });

  test('a list edit brings in the latest, keeping older pages', () async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    final repo = _AudienceUserRepository();
    final media = FakeMediaRepository();
    final vm = FeedViewModel(
      userRepository: repo,
      mediaRepository: media,
      authViewModel: authVm,
    );
    addTearDown(vm.dispose);
    List<int> ids() => vm.activities.map((a) => a.id).toList();
    await vm.loadFeed();
    await vm.refreshLatestIfStale();
    expect(repo.requests, [false], reason: 'nothing changed');

    // 9 went up to 10 (AniList joins updates); 7 is past this page.
    repo.allItems = [repo.item(10, 'TestUser'), repo.item(8, 'Alice')];
    repo.failNext = true;
    media.tellSaved(sampleEntry());
    await pumpEventQueue();
    await vm.refreshLatestIfStale();
    expect(ids(), [9, 8, 7], reason: 'failed: kept, and tried again later');
    await vm.refreshLatestIfStale();
    expect(ids(), [10, 8, 7]);

    // In the friends tab it only drops the other one, which reloads.
    await vm.showAudience(const FeedAudience.friends());
    media.tellSaved(sampleEntry());
    await pumpEventQueue();
    final before = repo.requests.length;
    await vm.refreshLatestIfStale();
    expect(repo.requests, hasLength(before));
    await vm.showAudience(const FeedAudience.everyone());
    expect(ids(), [10, 8]);
  });

  test('following nobody, the feed is read once and still gets what the '
      'viewer does', () async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    final repo = _AudienceUserRepository()
      ..following = const []
      ..allItems = [];
    final media = FakeMediaRepository();
    final vm = FeedViewModel(
      userRepository: repo,
      mediaRepository: media,
      authViewModel: authVm,
    );
    addTearDown(vm.dispose);
    await vm.loadFeed();
    await vm.loadFeed();
    expect(repo.requests, hasLength(1));

    repo.allItems = [repo.item(9, 'TestUser')];
    media.tellSaved(sampleEntry());
    await pumpEventQueue();
    await vm.loadFeed();
    await vm.refreshLatestIfStale();
    expect(vm.activities.map((a) => a.id), [9]);
    expect(repo.requests, hasLength(2));
  });

  testWidgets('edits in a row with the feed open cost one read', (
    tester,
  ) async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    final repo = _AudienceUserRepository();
    final media = FakeMediaRepository();
    final vm = FeedViewModel(
      userRepository: repo,
      mediaRepository: media,
      authViewModel: authVm,
    );
    addTearDown(vm.dispose);
    await vm.loadFeed();

    vm.feedShown();
    media.tellSaved(sampleEntry());
    await tester.pump(const Duration(milliseconds: 800));
    media.tellSaved(sampleEntry());
    await tester.pump(const Duration(milliseconds: 800));
    expect(repo.requests, hasLength(1));
    await tester.pump(FeedChanges.delay);
    expect(repo.requests, hasLength(2));
  });

  testWidgets('following someone reloads the feed: now if it is on screen, '
      'else when it is opened', (tester) async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    final repo = _AudienceUserRepository();
    final vm = FeedViewModel(
      userRepository: repo,
      mediaRepository: FakeMediaRepository(),
      authViewModel: authVm,
    );
    addTearDown(vm.dispose);
    await vm.loadFeed();
    await vm.loadFeed();
    expect(repo.requests, hasLength(1), reason: 'loaded and up to date');

    repo.tell(const FollowChanged(2, isFollowing: true));
    await tester.pump(FeedChanges.delay * 2);
    expect(repo.requests, hasLength(1), reason: 'hidden: it waits');
    repo.failNext = true;
    await vm.loadFeed();
    expect(vm.error, isNotNull);
    await vm.loadFeed();
    expect(vm.error, isNull);
    expect(repo.requests, hasLength(3), reason: 'a failed reload is retried');
    await vm.loadFeed();
    expect(repo.requests, hasLength(3));

    // Changing one's mind costs one reload.
    vm.feedShown();
    repo.tell(const FollowChanged(2, isFollowing: false));
    await tester.pump(const Duration(milliseconds: 800));
    repo.tell(const FollowChanged(2, isFollowing: true));
    await tester.pump(FeedChanges.delay);
    expect(repo.requests, hasLength(4));
    await tester.pump(FeedChanges.delay);
    expect(repo.requests, hasLength(4));
  });

  test('shows what the viewer did to an activity on other screens', () async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    final repo = _AudienceUserRepository();
    final vm = FeedViewModel(
      userRepository: repo,
      mediaRepository: FakeMediaRepository(),
      authViewModel: authVm,
    );
    addTearDown(vm.dispose);
    await vm.loadFeed();
    await vm.showAudience(const FeedAudience.friends());

    // 8 is in both tabs.
    repo
      ..tell(const ActivityChanged(8, isLiked: true, likeCount: 5))
      ..tell(const ActivityChanged(8, replyCount: 3));
    await pumpEventQueue();
    for (final audience in const [
      FeedAudience.friends(),
      FeedAudience.everyone(),
    ]) {
      await vm.showAudience(audience);
      final activity = vm.activities.firstWhere((a) => a.id == 8);
      expect(activity.isLiked, isTrue);
      expect(activity.likeCount, 5);
      expect(activity.replyCount, 3);
    }

    vm.toggleSelection(vm.activities.firstWhere((a) => a.id == 7));
    repo.tell(const ActivityDeleted(7));
    await pumpEventQueue();
    expect(vm.activities.map((a) => a.id), [9, 8]);
    expect(vm.hasSelection, isFalse);
  });

  test('switching tabs during a refresh still loads the shown one', () async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    final vm = FeedViewModel(
      userRepository: _AudienceUserRepository(),
      mediaRepository: FakeMediaRepository(),
      authViewModel: authVm,
    );
    addTearDown(vm.dispose);

    final loading = vm.loadFeed();
    await vm.showAudience(const FeedAudience.friends());
    await loading;
    await pumpEventQueue();
    expect(vm.activities.map((a) => a.id), [8, 5]);
    expect(vm.isLoading, isFalse);
  });

  test('selects only own activities and bulk-deletes them', () async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    final userRepo = _OwnActivitiesUserRepository()..failDeleteId = 3;
    final vm = FeedViewModel(
      userRepository: userRepo,
      mediaRepository: FakeMediaRepository(),
      authViewModel: authVm,
    );
    addTearDown(vm.dispose);
    await vm.loadFeed();

    final [mine, alices, mineToo] = vm.activities;
    expect(vm.toggleSelection(alices), isFalse, reason: 'not own');
    expect(vm.toggleSelection(mine), isTrue);
    expect(vm.toggleSelection(mineToo), isTrue);
    expect(vm.selectedIds, {1, 3});

    final deleted = await vm.deleteSelected(vm.selectedOwnActivities);
    expect(deleted, [1]);
    expect(userRepo.deleted, [1]);
    expect(vm.activities.map((a) => a.id), [2, 3], reason: '3 rolled back');
    expect(vm.selectedIds, {3}, reason: 'failed one stays selected');
    expect(vm.isDeletingSelected, isFalse);

    vm.clearSelection();
    expect(vm.hasSelection, isFalse);
  });

  test(
    '"watching now": an update leads once, then the titles take turns',
    () async {
      final authVm = AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');
      addTearDown(authVm.dispose);
      final repo = _WatchingUserRepository();
      final preferences = FeedPreferencesRepository(
        storage: AuthStorageService(),
      );

      Future<List<int>> visit() async {
        final vm = FeedViewModel(
          userRepository: repo,
          mediaRepository: FakeMediaRepository(),
          authViewModel: authVm,
          feedPreferences: preferences,
        );
        await vm.loadFeed();
        vm.feedShown();
        final ids = [for (final g in vm.watchingGroups) g.media.id];
        vm.dispose();
        await pumpEventQueue();
        return ids;
      }

      expect(await visit(), [9, 1, 2, 3]);
      // Seen, the update waits behind the others; the turn moved on by one.
      expect(await visit(), [2, 3, 1, 9]);
      expect(await visit(), [3, 1, 9, 2]);
    },
  );
}

/// Three titles friends touched weeks ago and one read an hour ago.
class _WatchingUserRepository extends FakeUserRepository {
  _WatchingUserRepository() : super(FakeMediaRepository());

  static FollowingMediaGroup group(int id, Duration ago) => FollowingMediaGroup(
    media: Media(
      id: id,
      type: MediaType.manga,
      title: MediaTitle(userPreferred: 'Title $id'),
    ),
    entries: const [],
    latestUpdatedAt:
        DateTime.now().subtract(ago).millisecondsSinceEpoch ~/ 1000,
  );

  final groups = [
    group(1, const Duration(days: 20)),
    group(2, const Duration(days: 30)),
    group(3, const Duration(days: 40)),
    group(9, const Duration(hours: 1)),
  ];

  @override
  Future<List<FollowingMediaGroup>> getFollowingCurrentMedia({
    int? excludeUserId,
    String? excludeUsername,
    bool forceRefresh = false,
  }) async => groups;
}
