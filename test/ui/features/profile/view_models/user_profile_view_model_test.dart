import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/user_profile_view_model.dart';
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
    'UserProfileViewModel loads full profile and rolls back failed follow',
    () async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final mediaRepo = FakeMediaRepository();
      final userRepo = FakeUserRepository(mediaRepo);
      final vm = UserProfileViewModel(
        username: 'asteristicco',
        userRepository: userRepo,
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );

      await vm.loadProfile();
      expect(vm.data?.profile.name, 'asteristicco');
      expect(vm.data?.cleanAbout, 'Fã de scifi\ne mangá');
      expect(
        vm.data?.favourites.anime.first.title.userPreferred,
        'Steins;Gate',
      );
      expect(vm.data?.followersCount, 15);
      expect(vm.data?.isFollowing, isFalse);

      await vm.toggleFollow();
      expect(vm.data?.isFollowing, isTrue);
      expect(vm.data?.followersCount, 16);

      // Their id is 20: told of its own change, then unfollowed elsewhere.
      userRepo.tell(const FollowChanged(20, isFollowing: true));
      await pumpEventQueue();
      expect(vm.data?.followersCount, 16, reason: 'already counted');
      userRepo
        ..tell(const FollowChanged(20, isFollowing: false))
        ..tell(const FollowChanged(21, isFollowing: true));
      await pumpEventQueue();
      expect(vm.data?.isFollowing, isFalse);
      expect(vm.data?.followersCount, 15);
      await vm.toggleFollow();

      userRepo.failNextFollow = true;
      await expectLater(vm.toggleFollow(), throwsA(isA<AniListException>()));
      expect(vm.data?.isFollowing, isTrue);
      expect(vm.data?.followersCount, 16);
    },
  );

  test(
    'UserProfileViewModel filters/sorts friend lists and paginates activities',
    () async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final mediaRepo = FakeMediaRepository()
        ..userListBuilder = (user, type) {
          if (type != MediaType.anime) return const [];
          return const [
            MediaListEntry(
              id: 1,
              mediaId: 101,
              status: MediaListStatus.repeating,
              score: 9.0,
              progress: 5,
              media: Media(
                id: 101,
                type: MediaType.anime,
                title: MediaTitle(userPreferred: 'Mob Psycho 100'),
                format: 'TV',
                genres: ['Action', 'Comedy'],
                status: 'FINISHED',
              ),
            ),
            MediaListEntry(
              id: 2,
              mediaId: 102,
              status: MediaListStatus.completed,
              score: 8.0,
              progress: 1,
              media: Media(
                id: 102,
                type: MediaType.anime,
                title: MediaTitle(userPreferred: 'Your Name'),
                format: 'MOVIE',
                genres: ['Drama', 'Romance'],
                status: 'FINISHED',
              ),
            ),
          ];
        };

      final userRepo = FakeUserRepository(mediaRepo)
        ..userActivitiesBuilder = (userId, page, filter) {
          return FeedActivitiesPage(
            items: [
              FeedActivityItem(
                id: 500 + page + filter.index * 10,
                kind: filter == FeedFilter.posts
                    ? FeedActivityKind.text
                    : FeedActivityKind.list,
                user: const SocialUserSummary(id: 20, name: 'asteristicco'),
                createdAt: 1000 - page,
                likeCount: 1,
                isLiked: false,
                replyCount: 0,
                text: filter == FeedFilter.posts ? 'Post #$page' : '',
              ),
            ],
            hasNextPage: page == 1,
            currentPage: page,
          );
        };

      final vm = UserProfileViewModel(
        username: 'asteristicco',
        userRepository: userRepo,
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );

      await vm.loadProfile();
      await vm.loadUserList(MediaType.anime);

      expect(vm.countForStatus(MediaListStatus.current), 1);
      vm.setSelectedStatus(MediaListStatus.current);
      expect(vm.filteredEntries.map((e) => e.mediaId), [101]);

      vm.setSelectedStatus(null);
      vm.applyFilters(
        quickFilter: ListQuickFilter.finished,
        formatFilter: 'MOVIE',
        sortOption: ListSortOption.title,
        sortAscending: true,
      );
      expect(vm.filteredEntries.map((e) => e.media.title.userPreferred), [
        'Your Name',
      ]);

      vm.clearFilters();
      vm.setFilterQuery('mob');
      expect(vm.filteredEntries.map((e) => e.mediaId), [101]);

      await vm.setActivityFilter(FeedFilter.posts);
      expect(vm.data?.activities.length, 1);
      expect(vm.data?.activities.first.kind, FeedActivityKind.text);
      expect(vm.data?.activitiesHasNextPage, isTrue);

      await vm.loadMoreActivities();
      expect(vm.data?.activities.length, 2);
      expect(vm.data?.activitiesHasNextPage, isFalse);
    },
  );
}
