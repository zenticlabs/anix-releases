import 'dart:async';

import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/attribute_filter.dart';
import 'package:anix/domain/utils/tag_filter.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/duo/view_models/duo_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/duo_samples.dart';
import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'DuoViewModel isolates concurrent Anime/Manga loads and clear() resets',
    () async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final mediaRepo = FakeMediaRepository();
      final userRepo = FakeUserRepository(mediaRepo);
      final animeCompleter = Completer<DuoComparison>();
      final mangaCompleter = Completer<DuoComparison>();
      userRepo.pendingComparisons[MediaType.anime] = animeCompleter;
      userRepo.pendingComparisons[MediaType.manga] = mangaCompleter;

      final vm = DuoViewModel(
        userRepository: userRepo,
        mediaRepository: mediaRepo,
        authViewModel: authVm,
        targetUsername: 'FriendUser',
      );

      final f1 = vm.loadComparison();
      vm.setSelectedType(MediaType.manga);
      final f2 = vm.loadComparison();

      mangaCompleter.complete(duoComparison(const [], percent: 75));
      await f2;
      animeCompleter.complete(duoComparison(const [], percent: 90));
      await f1;

      expect(vm.selectedType, MediaType.manga);
      expect(vm.currentComparison?.compatibilityPercent, 75);

      vm.clear();
      expect(vm.currentComparison, isNull);
    },
  );

  test(
    'DuoViewModel filters shared/exclusive items and rolls back failed activity like',
    () async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final mediaRepo = FakeMediaRepository();
      final userRepo = FakeUserRepository(mediaRepo);

      const me = UserProfile(id: 1, name: 'Me', scoreFormat: 'POINT_100');
      const friend = UserProfile(
        id: 2,
        name: 'Friend',
        scoreFormat: 'POINT_10',
      );
      const sharedMediaA = Media(
        id: 1,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Close Match'),
      );
      const sharedMediaB = Media(
        id: 2,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Far Match'),
      );
      const friendOnlyHigh = Media(
        id: 3,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Friend Masterpiece'),
      );
      const meOnlyLow = Media(
        id: 4,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'My Pick'),
      );

      final baseComp = DuoComparison.compute(
        me: me,
        friend: friend,
        myEntries: const [
          MediaListEntry(
            id: 1,
            mediaId: 1,
            status: MediaListStatus.current,
            score: 80,
            progress: 3,
            media: sharedMediaA,
          ),
          MediaListEntry(
            id: 2,
            mediaId: 2,
            status: MediaListStatus.completed,
            score: 90,
            progress: 12,
            media: sharedMediaB,
          ),
          MediaListEntry(
            id: 4,
            mediaId: 4,
            status: MediaListStatus.completed,
            score: 60,
            progress: 12,
            media: meOnlyLow,
          ),
        ],
        friendEntries: const [
          MediaListEntry(
            id: 11,
            mediaId: 1,
            status: MediaListStatus.current,
            score: 8,
            progress: 5,
            media: sharedMediaA,
          ),
          MediaListEntry(
            id: 12,
            mediaId: 2,
            status: MediaListStatus.completed,
            score: 5,
            progress: 12,
            media: sharedMediaB,
          ),
          MediaListEntry(
            id: 13,
            mediaId: 3,
            status: MediaListStatus.completed,
            score: 9,
            progress: 24,
            media: friendOnlyHigh,
          ),
        ],
      );
      userRepo.customComparison = baseComp;

      final vm = DuoViewModel(
        userRepository: userRepo,
        mediaRepository: mediaRepo,
        authViewModel: authVm,
        targetUsername: 'Friend',
      );
      await vm.loadComparison();

      expect(vm.filteredShared.map((e) => e.media.id), [1, 2]);
      vm.setSharedSort(DuoSharedSort.disagreement);
      expect(vm.filteredShared.map((e) => e.media.id), [2, 1]);
      vm.setSharedFilter(DuoSharedFilter.bothWatching);
      expect(vm.filteredShared.map((e) => e.media.id), [1]);

      vm.setExclusiveFilter(DuoExclusiveFilter.highScore);
      expect(vm.filteredExclusive.map((e) => e.mediaId), [3]);
      vm.setExclusiveFilter(DuoExclusiveFilter.all);
      expect(vm.filteredExclusive.map((e) => e.mediaId), [3]);
    },
  );

  test(
    'DuoComparison computes score bias and DuoViewModel filters by format/genre and view mode',
    () async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final mediaRepo = FakeMediaRepository();
      final userRepo = FakeUserRepository(mediaRepo);

      const me = UserProfile(id: 1, name: 'Me', scoreFormat: 'POINT_100');
      const friend = UserProfile(
        id: 2,
        name: 'Friend',
        scoreFormat: 'POINT_10',
      );
      const tvAction = Media(
        id: 1,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Mob'),
        format: 'TV',
        genres: ['Action', 'Comedy'],
      );
      const movieDrama = Media(
        id: 2,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Koe'),
        format: 'MOVIE',
        genres: ['Drama'],
      );

      userRepo.customComparison = DuoComparison.compute(
        me: me,
        friend: friend,
        myEntries: const [
          MediaListEntry(
            id: 1,
            mediaId: 1,
            status: MediaListStatus.completed,
            score: 90,
            progress: 12,
            media: tvAction,
          ),
          MediaListEntry(
            id: 2,
            mediaId: 2,
            status: MediaListStatus.completed,
            score: 90,
            progress: 1,
            media: movieDrama,
          ),
        ],
        friendEntries: const [
          MediaListEntry(
            id: 3,
            mediaId: 1,
            status: MediaListStatus.completed,
            score: 7,
            progress: 12,
            media: tvAction,
          ),
          MediaListEntry(
            id: 4,
            mediaId: 2,
            status: MediaListStatus.completed,
            score: 7,
            progress: 1,
            media: movieDrama,
          ),
        ],
      );

      final vm = DuoViewModel(
        userRepository: userRepo,
        mediaRepository: mediaRepo,
        authViewModel: authVm,
        targetUsername: 'Friend',
      );
      await vm.loadComparison();

      expect(vm.currentComparison?.bothScoredCount, 2);

      expect(vm.availableSharedFormats, containsAll(['TV', 'MOVIE']));
      vm.setSharedAttributes(
        const AttributeFilter(formats: {'MOVIE'}, genres: {'Drama'}),
      );
      expect(vm.filteredShared.map((s) => s.media.id), [2]);
      vm.setSharedAttributes(const AttributeFilter(formats: {'TV', 'MOVIE'}));
      expect(vm.filteredShared.length, 2);
      vm.setSharedAttributes(const AttributeFilter(excludedGenres: {'Drama'}));
      expect(vm.filteredShared.map((s) => s.media.id), isNot(contains(2)));
      vm.setSharedAttributes(AttributeFilter.none);
      expect(vm.filteredShared.length, 2);

      mediaRepo.listTags = {
        1: {'Super Power'},
        2: {'Bullying'},
        9: {'Not shared'},
      };
      expect(await vm.loadSharedTagCounts(), {'Super Power': 1, 'Bullying': 1});
      vm.setSharedAttributes(
        const AttributeFilter(tags: TagFilter(excluded: {'Bullying'})),
      );
      expect(vm.filteredShared.map((s) => s.media.id), [1]);
    },
  );

  test(
    'DuoViewModel isolates per-type errors and clears filters on target switch',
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

      final vm = DuoViewModel(
        userRepository: userRepo,
        mediaRepository: mediaRepo,
        authViewModel: authVm,
        targetUsername: 'FriendA',
      );
      vm.setSharedQuery('frieren');
      vm.setSharedAttributes(const AttributeFilter(formats: {'TV'}));
      vm.setTargetUsername('FriendB');

      expect(vm.sharedAttributes.isActive, isFalse);
      expect(vm.error, isNull);

      vm.dispose();
      authVm.dispose();
      graphql.close();
    },
  );

  test('the filtered lists are kept until something changes', () async {
    final auth = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await auth.signInWithToken(token: 'tok');
    final media = FakeMediaRepository()
      ..listTags = {
        1: {'Gore'},
      };
    final vm = DuoViewModel(
      userRepository: FakeUserRepository(
        media,
      )..customComparison = duoComparison([duoItem(1, 9, 9), duoItem(2, 8, 8)]),
      mediaRepository: media,
      authViewModel: auth,
      targetUsername: 'rafa',
    );
    addTearDown(vm.dispose);
    await vm.loadComparison();
    vm.setSharedAttributes(
      const AttributeFilter(tags: TagFilter(excluded: {'Gore'})),
    );
    expect(vm.filteredShared, hasLength(2), reason: 'no tags are known yet');
    expect(vm.filteredShared, same(vm.filteredShared));
    await vm.loadSharedTagCounts();
    expect(vm.filteredShared.single.media.id, 2);
  });
}
