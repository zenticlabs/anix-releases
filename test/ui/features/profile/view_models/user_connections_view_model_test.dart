import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/features/profile/view_models/user_connections_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_media_repository.dart';

class _ConnectionsUserRepository extends UserRepository {
  _ConnectionsUserRepository()
    : super(
        graphqlService: AniListGraphqlService(),
        mediaRepository: FakeMediaRepository(),
      );

  final calls = <String>[];

  SocialUsersPage _page(String kind, int page) => SocialUsersPage(
    items: [
      SocialUserSummary(id: page * 10, name: '$kind$page'),
      // Repeated on every page: must not be listed twice.
      const SocialUserSummary(id: 1, name: 'dup'),
    ],
    hasNextPage: page < 2,
    currentPage: page,
  );

  @override
  Future<SocialUsersPage> getFollowerUsersPage(
    int userId, {
    bool forceRefresh = false,
    int page = 1,
    int perPage = 30,
  }) async {
    calls.add('followers:$userId:$page');
    return _page('follower', page);
  }

  @override
  Future<SocialUsersPage> getFollowingUsersPage(
    int userId, {
    bool forceRefresh = false,
    int page = 1,
    bool optional = false,
  }) async {
    calls.add('following:$userId:$page');
    return _page('following', page);
  }
}

void main() {
  test('pages each tab on demand and stops at the last page', () async {
    final repo = _ConnectionsUserRepository();
    final vm = UserConnectionsViewModel(
      userRepository: repo,
      userId: 7,
      showFollowers: true,
    );
    addTearDown(vm.dispose);

    await vm.loadNextPage();
    await vm.loadNextPage();
    await vm.loadNextPage(); // no more pages: no request
    expect(vm.items.map((u) => u.name), ['follower1', 'dup', 'follower2']);
    expect(vm.hasMore, isFalse);

    vm.switchMode(false);
    await pumpEventQueue();
    expect(vm.showFollowers, isFalse);
    expect(vm.items.map((u) => u.name), ['following1', 'dup']);

    vm.switchMode(true); // already loaded: no request
    expect(repo.calls, ['followers:7:1', 'followers:7:2', 'following:7:1']);
  });
}
