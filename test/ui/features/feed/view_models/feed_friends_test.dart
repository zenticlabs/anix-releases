import 'package:anix/data/repositories/feed_preferences_repository.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/feed_audience.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';

FeedActivityItem _item(int id, SocialUserSummary user) => FeedActivityItem(
  id: id,
  kind: FeedActivityKind.text,
  user: user,
  createdAt: id,
  likeCount: 0,
  isLiked: false,
  replyCount: 0,
  text: 'post $id',
);

/// Follows 12 of 1,024 people; the last two posted.
class _Repository extends FakeUserRepository {
  _Repository() : super(FakeMediaRepository()) {
    following = [for (var i = 10; i < 22; i++) friend(i)];
    followingTotal = 1024;
    userActivitiesBuilder = (userId, page, _) {
      userReads.add((userId, page));
      return FeedActivitiesPage(
        items: [_item(5, friend(userId))],
        hasNextPage: true,
        currentPage: page,
      );
    };
  }

  final userReads = <(int, int)>[];

  static SocialUserSummary friend(int id) =>
      SocialUserSummary(id: id, name: 'friend$id');

  @override
  Future<FeedActivitiesPage> getFollowingActivities({
    int page = 1,
    int perPage = 25,
    FeedFilter filter = FeedFilter.all,
    int? excludeUserId,
    bool forceRefresh = false,
    bool optional = false,
  }) async => FeedActivitiesPage(
    items: [
      _item(9, friend(21)),
      _item(8, const SocialUserSummary(id: 1, name: 'TestUser')),
      _item(7, friend(20)),
    ],
    hasNextPage: false,
    currentPage: page,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late _Repository repo;
  Future<FeedViewModel> open() async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    repo = _Repository();
    final vm = FeedViewModel(
      userRepository: repo,
      mediaRepository: FakeMediaRepository(),
      authViewModel: authVm,
      feedPreferences: FeedPreferencesRepository(storage: AuthStorageService()),
    );
    addTearDown(vm.dispose);
    await vm.loadFeed();
    return vm;
  }

  List<int> shortcuts(FeedViewModel vm) => [
    for (final friend in vm.friendShortcuts) friend.id,
  ];

  test('at most eight shortcuts: pinned, who posted last, the rest', () async {
    final vm = await open();
    expect(vm.friendsTotal, 1024);
    expect(shortcuts(vm), [21, 20, 10, 11, 12, 13, 14, 15]);

    vm.togglePin(_Repository.friend(500));
    expect(shortcuts(vm), [500, 21, 20, 10, 11, 12, 13, 14]);
    await pumpEventQueue();

    final later = await open();
    expect(shortcuts(later).first, 500, reason: 'kept on the device');
    expect(later.pinnedFriends.single.name, 'friend500');
    later.togglePin(later.pinnedFriends.single);
    expect(shortcuts(later).first, 21);
  });

  test("a friend's activities cost one read, and none to go back", () async {
    final vm = await open();
    final showing = vm.showAudience(FeedAudience.one(_Repository.friend(21)));
    expect(vm.activities.map((a) => a.id), [9], reason: 'known already');
    await showing;
    expect(repo.userReads, [(21, 1)]);
    expect(vm.activities.map((a) => a.id), [9, 5]);
    expect(shortcuts(vm).take(2), [21, 20], reason: 'the order stays');

    await vm.showAudience(const FeedAudience.everyone());
    await vm.showAudience(FeedAudience.one(_Repository.friend(21)));
    expect(repo.userReads, [(21, 1)]);
  });

  test('unfollowing the friend shown goes back to everyone', () async {
    final vm = await open();
    vm.togglePin(_Repository.friend(21));
    await vm.showAudience(FeedAudience.one(_Repository.friend(21)));
    repo.tell(const FollowChanged(21, isFollowing: false));
    await pumpEventQueue();
    expect(vm.audience, const FeedAudience.everyone());
    expect(vm.activities.map((a) => a.id), [8, 7]);
    expect(vm.pinnedFriends, isEmpty);
    expect(shortcuts(vm), isNot(contains(21)));
    expect(vm.friendsTotal, 1023);
  });
}
