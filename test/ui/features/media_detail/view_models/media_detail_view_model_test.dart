import 'dart:async';

import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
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
    'MediaDetailViewModel loads details and propagates forceRefresh',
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

      const initial = Media(
        id: 50,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Frieren'),
      );
      final vm = MediaDetailViewModel(
        mediaRepository: mediaRepo,
        userRepository: userRepo,
        authViewModel: authVm,
        initialMedia: initial,
      );

      await vm.loadDetails();
      await vm.loadDetails(forceRefresh: true);

      expect(mediaRepo.mediaDetailsCalls, 2);
      expect(vm.media.genres, contains('Adventure'));
      expect(vm.error, isNull);

      vm.dispose();
      authVm.dispose();
      graphql.close();
    },
  );

  test('toggleFavourite shows at once, keeps guests out and undoes a '
      'failure', () async {
    final mediaRepo = RaceFakeMediaRepository();
    final authRepo = FakeAuthRepository();
    final authVm = AuthViewModel(
      authRepository: authRepo,
      enableDeepLinks: false,
    );
    await authVm.initialize();
    final vm = MediaDetailViewModel(
      mediaRepository: mediaRepo,
      authViewModel: authVm,
      initialMedia: const Media(
        id: 50,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Frieren'),
      ),
    );
    addTearDown(vm.dispose);
    addTearDown(authVm.dispose);

    expect(vm.isFavourite, isNull);
    await vm.loadDetails();
    expect(vm.isFavourite, isFalse);
    expect(await vm.toggleFavourite(), isNull);
    expect(mediaRepo.favouriteCalls, isEmpty);

    authRepo.lastSignedToken = 'token';
    await authVm.initialize();
    final saving = vm.toggleFavourite();
    expect(vm.isFavourite, isTrue);
    expect(await vm.toggleFavourite(), isNull, reason: 'one at a time');
    expect(await saving, isTrue);
    expect(mediaRepo.favouriteCalls, [true]);

    mediaRepo.favouriteError = const AniListException(
      AniListErrorCode.mediaNotFound,
    );
    await expectLater(vm.toggleFavourite(), throwsA(isA<AniListException>()));
    expect(vm.isFavourite, isTrue);
  });

  testWidgets('friends come with the details, or below them when late', (
    tester,
  ) async {
    for (final (delay, isLate) in const [
      (Duration(milliseconds: 100), false),
      (Duration(seconds: 2), true),
    ]) {
      final mediaRepo = RaceFakeMediaRepository();
      final authVm = AuthViewModel(
        authRepository: CountingAuthRepository(
          graphqlService: AniListGraphqlService(),
          storageService: AuthStorageService(),
        ),
        enableDeepLinks: false,
      );
      await authVm.initialize();
      final vm = MediaDetailViewModel(
        mediaRepository: mediaRepo,
        userRepository: _SlowFriendsRepository(mediaRepo, delay),
        authViewModel: authVm,
        initialMedia: const Media(
          id: 50,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'Frieren'),
        ),
      );
      int? friendsWithDetails;
      vm.addListener(() {
        if (vm.hasDetails) friendsWithDetails ??= vm.followingEntries.length;
      });
      unawaited(vm.loadDetails());
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 400));
      expect(friendsWithDetails, isLate ? 0 : 1);
      await tester.pump(const Duration(seconds: 2));
      expect(vm.followingEntries, hasLength(1));
      expect(vm.isFollowingLate, isLate);
      vm.dispose();
      authVm.dispose();
    }
  });
}

class _SlowFriendsRepository extends RaceFakeUserRepository {
  _SlowFriendsRepository(super.mediaRepository, this.delay);

  final Duration delay;

  @override
  Future<List<FollowingMediaEntry>> getFollowingOnMedia(
    int mediaId, {
    int? excludeUserId,
    String? excludeUsername,
    bool forceRefresh = false,
  }) => Future.delayed(
    delay,
    () => const [
      FollowingMediaEntry(
        user: SocialUserSummary(id: 2, name: 'friend'),
        status: MediaListStatus.current,
        progress: 3,
        score: 8,
        updatedAt: 0,
      ),
    ],
  );
}
