import 'dart:async';

import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'ProfileViewModel does not leave loadingMore stuck on filter switch and rolls back filter on error',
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

      final vm = ProfileViewModel(
        userRepository: userRepo,
        authViewModel: authVm,
      );
      await vm.loadProfile();

      final page2Completer = Completer<FeedActivitiesPage>();
      userRepo.feedPageCompleter = page2Completer;

      final moreFuture = vm.loadMoreActivities();
      expect(vm.isLoadingMoreActivities, isTrue);

      userRepo.failNextUserActivities = true;
      await vm.setActivityFilter(FeedFilter.lists);

      expect(vm.isLoadingMoreActivities, isFalse);
      expect(vm.isLoadingActivities, isFalse);
      expect(vm.activityFilter, FeedFilter.all);
      expect(vm.activityError, isNotNull);

      page2Completer.complete(
        const FeedActivitiesPage(items: [], hasNextPage: false, currentPage: 2),
      );
      await moreFuture;
      expect(vm.isLoadingMoreActivities, isFalse);

      vm.dispose();
      authVm.dispose();
      graphql.close();
    },
  );

  test('applyFavourite edits the profile shown', () async {
    final authRepo = FakeAuthRepository()..lastSignedToken = 'token';
    final authVm = AuthViewModel(
      authRepository: authRepo,
      enableDeepLinks: false,
    );
    await authVm.initialize();
    final vm = ProfileViewModel(
      userRepository: RaceFakeUserRepository(RaceFakeMediaRepository()),
      authViewModel: authVm,
    );
    addTearDown(vm.dispose);
    addTearDown(authVm.dispose);
    await vm.loadProfile();
    final before = vm.data!.favourites.anime.length;

    const media = Media(
      id: 777,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: 'Mushishi'),
    );
    vm.applyFavourite(media, favourite: true);
    expect(vm.data!.favourites.anime.last.id, 777);
    expect(vm.profile!.favouriteAnimeIds, contains(777));

    vm.applyFavourite(media, favourite: false);
    expect(vm.data!.favourites.anime.length, before);
    expect(vm.profile!.favouriteAnimeIds, isNot(contains(777)));
  });

  test('shows what the viewer did on other screens', () async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository()..lastSignedToken = 'token',
      enableDeepLinks: false,
    );
    await authVm.initialize();
    addTearDown(authVm.dispose);
    final repo = FakeUserRepository(FakeMediaRepository());
    final vm = ProfileViewModel(userRepository: repo, authViewModel: authVm);
    addTearDown(vm.dispose);
    await vm.loadProfile();
    final following = vm.data!.followingCount;
    const post = FeedActivityItem(
      id: 1,
      kind: FeedActivityKind.text,
      user: SocialUserSummary(id: 1, name: 'TestUser'),
      createdAt: 1,
      likeCount: 0,
      isLiked: false,
      replyCount: 0,
      text: 'post',
    );

    repo
      ..tell(const ActivityPosted(post))
      ..tell(const ActivityChanged(1, isLiked: true, likeCount: 1));
    await pumpEventQueue();
    expect(vm.data!.activities.first.id, 1);
    expect(vm.data!.activities.first.isLiked, isTrue);

    const maki = UserCharacterFavourite(id: 34470, name: 'Kurisu Makise');
    repo.tell(const CharacterFavouriteChanged(maki, isFavourite: true));
    await pumpEventQueue();
    expect(vm.data!.favourites.characters.last.id, 34470);
    expect(vm.profile!.favouriteCharacterIds, contains(34470));
    repo.tell(const CharacterFavouriteChanged(maki, isFavourite: false));
    await pumpEventQueue();
    expect(vm.profile!.favouriteCharacterIds, isNot(contains(34470)));

    const oda = UserStaffFavourite(id: 96881, name: 'Eiichiro Oda');
    repo.tell(const StaffFavouriteChanged(oda, isFavourite: true));
    await pumpEventQueue();
    expect(vm.data!.favourites.staff.last.id, 96881);

    repo.tell(const FollowChanged(9, isFollowing: true));
    await pumpEventQueue();
    expect(vm.data!.followingCount, following + 1);
    repo.tell(const FollowChanged(9, isFollowing: false));
    await pumpEventQueue();
    expect(vm.data!.followingCount, following);

    var notified = 0;
    vm.addListener(() => notified++);
    repo
      ..tell(const ActivityDeleted(1))
      ..tell(const ActivityDeleted(404));
    await pumpEventQueue();
    expect(vm.data!.activities.any((a) => a.id == 1), isFalse);
    expect(notified, 1, reason: 'an activity it lacks changes nothing');
  });
}
