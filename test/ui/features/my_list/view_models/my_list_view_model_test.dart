import 'dart:async';

import 'package:anix/data/repositories/list_preferences_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/sample_entries.dart';

/// Has a list saved from an earlier launch, one episode behind.
class _SavedMediaRepository extends FakeMediaRepository {
  static MediaListEntry entry(int progress) => MediaListEntry(
    id: 10,
    mediaId: 100,
    status: MediaListStatus.current,
    score: 0,
    progress: progress,
    media: const Media(
      id: 100,
      type: MediaType.anime,
      episodes: 24,
      title: MediaTitle(userPreferred: 'Frieren'),
    ),
  );

  @override
  Future<List<MediaListEntry>?> savedUserList({
    required String userName,
    required MediaType type,
  }) async => type == MediaType.anime ? [entry(3)] : null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('saved list', () {
    late _SavedMediaRepository repo;
    late Completer<List<MediaListEntry>> fresh;
    late MyListViewModel vm;

    setUp(() async {
      final authVm = AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');
      fresh = Completer();
      repo = _SavedMediaRepository()..pendingLists[MediaType.anime] = fresh;
      vm = MyListViewModel(mediaRepository: repo, authViewModel: authVm);
      unawaited(vm.loadLists(both: true));
      await pumpEventQueue();
    });

    test('shows until the fresh one arrives', () async {
      expect(vm.allEntries.single.progress, 3);
      expect(vm.hasLoaded, isFalse);
      fresh.complete([_SavedMediaRepository.entry(5)]);
      await pumpEventQueue();
      expect(vm.allEntries.single.progress, 5);
      expect(vm.hasLoaded, isTrue);
    });

    test('+1 waits for the fresh list and saves on top of it', () async {
      final tap = vm.incrementProgress(vm.allEntries.single);
      await pumpEventQueue();
      expect(repo.saveCalls, 0);
      fresh.complete([_SavedMediaRepository.entry(3)]);
      expect((await tap).progress, 4);
      expect(repo.saveCalls, 1);
    });

    test('+1 on an old number saves nothing and shows the real one', () async {
      final tap = vm.incrementProgress(vm.allEntries.single);
      fresh.complete([_SavedMediaRepository.entry(5)]);
      expect((await tap).progress, 5);
      expect(repo.saveCalls, 0);
    });

    test('+1 fails with the load, and can be tried again', () async {
      final entry = vm.allEntries.single;
      final tap = vm.incrementProgress(entry);
      fresh.completeError(const AniListException(AniListErrorCode.offline));
      await expectLater(tap, throwsA(isA<AniListException>()));
      repo.pendingLists.remove(MediaType.anime);
      repo.userListBuilder = (_, _) => [_SavedMediaRepository.entry(3)];
      await vm.loadLists(both: true);
      expect((await vm.incrementProgress(entry)).progress, 4);
    });
  });

  test(
    'MyListViewModel ignores stale responses when switching MediaType',
    () async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final mediaRepo = FakeMediaRepository();
      final animeCompleter = Completer<List<MediaListEntry>>();
      final mangaCompleter = Completer<List<MediaListEntry>>();
      mediaRepo.pendingLists[MediaType.anime] = animeCompleter;
      mediaRepo.pendingLists[MediaType.manga] = mangaCompleter;

      final vm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );

      final firstLoad = vm.loadLists();
      vm.setSelectedType(MediaType.manga);
      final secondLoad = vm.loadLists();

      const mangaEntry = MediaListEntry(
        id: 20,
        mediaId: 200,
        status: MediaListStatus.current,
        score: 8,
        progress: 5,
        media: Media(
          id: 200,
          type: MediaType.manga,
          title: MediaTitle(userPreferred: 'Vagabond'),
        ),
      );
      const animeEntry = MediaListEntry(
        id: 10,
        mediaId: 100,
        status: MediaListStatus.current,
        score: 9,
        progress: 3,
        media: Media(
          id: 100,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'Monster'),
        ),
      );

      mangaCompleter.complete([mangaEntry]);
      await secondLoad;
      animeCompleter.complete([animeEntry]);
      await firstLoad;

      expect(vm.selectedType, MediaType.manga);
      expect(vm.allEntries.length, 1);
      expect(vm.allEntries.first.media.type, MediaType.manga);
    },
  );

  test(
    'MyListViewModel incrementProgress rolls back on failure and skips at max',
    () async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final mediaRepo = FakeMediaRepository()..failNextSave = true;
      final vm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );

      const entry = MediaListEntry(
        id: 1,
        mediaId: 1,
        status: MediaListStatus.current,
        score: 9,
        progress: 10,
        media: Media(
          id: 1,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'Frieren'),
          episodes: 28,
        ),
      );

      await expectLater(vm.incrementProgress(entry), throwsException);
      expect(vm.findEntry(1)?.progress, 10);

      const maxedEntry = MediaListEntry(
        id: 1,
        mediaId: 1,
        status: MediaListStatus.completed,
        score: 9,
        progress: 28,
        media: Media(
          id: 1,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'Frieren'),
          episodes: 28,
        ),
      );
      final callsBefore = mediaRepo.saveCalls;
      final result = await vm.incrementProgress(maxedEntry);
      expect(result.progress, 28);
      expect(mediaRepo.saveCalls, callsBefore);
    },
  );

  test(
    'MyListViewModel promotes planning on +1, supports start/restore, filters and sort',
    () async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final mediaRepo = FakeMediaRepository();
      final completer = Completer<List<MediaListEntry>>();
      mediaRepo.pendingLists[MediaType.anime] = completer;

      final vm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );

      const planningEntry = MediaListEntry(
        id: 10,
        mediaId: 100,
        status: MediaListStatus.planning,
        score: 0,
        progress: 0,
        updatedAt: 100,
        media: Media(
          id: 100,
          type: MediaType.anime,
          format: 'TV',
          genres: ['Action', 'Supernatural'],
          status: 'RELEASING',
          averageScore: 88,
          title: MediaTitle(userPreferred: 'Dandadan'),
          episodes: 12,
          nextAiringEpisode: AiringEpisode(episode: 5, airingAt: 999999999),
        ),
      );
      const finishedPlanning = MediaListEntry(
        id: 11,
        mediaId: 101,
        status: MediaListStatus.planning,
        score: 0,
        progress: 0,
        updatedAt: 200,
        media: Media(
          id: 101,
          type: MediaType.anime,
          format: 'MOVIE',
          genres: ['Drama', 'Mystery'],
          status: 'FINISHED',
          averageScore: 92,
          title: MediaTitle(userPreferred: 'Apothecary Diaries'),
          episodes: 24,
        ),
      );

      final loadFuture = vm.loadLists();
      completer.complete([planningEntry, finishedPlanning]);
      await loadFuture;

      // "Todos" status (null) shows all entries.
      vm.setSelectedStatus(null);
      expect(vm.countForStatus(null), 2);
      expect(vm.filteredEntries.length, 2);
      expect(vm.availableFormats, containsAll(['TV', 'MOVIE']));
      expect(vm.genreCounts.keys, containsAll(['Action', 'Drama']));

      expect(
        vm.previewFilterCount(
          quickFilter: ListQuickFilter.all,
          formatFilter: 'MOVIE',
          genreFilters: {'Drama'},
        ),
        1,
      );
      vm.applyFilters(
        quickFilter: ListQuickFilter.all,
        formatFilter: 'MOVIE',
        genreFilters: {'Drama'},
        sortOption: ListSortOption.updated,
        sortAscending: false,
      );
      expect(vm.hasActiveFilters, isTrue);
      expect(vm.filteredEntries.map((e) => e.mediaId), [101]);
      vm.clearFilters();
      expect(vm.hasActiveFilters, isFalse);

      vm.setSelectedStatus(MediaListStatus.planning);
      expect(vm.filteredEntries.length, 2);

      vm.setQuickFilter(ListQuickFilter.releasing);
      expect(vm.filteredEntries.map((e) => e.mediaId), [100]);

      vm.setQuickFilter(ListQuickFilter.finished);
      expect(vm.filteredEntries.map((e) => e.mediaId), [101]);

      vm.setQuickFilter(ListQuickFilter.all);
      vm.setSortOption(ListSortOption.communityScore);
      expect(vm.filteredEntries.first.mediaId, 101);
      vm.setSortOption(ListSortOption.communityScore);
      expect(vm.filteredEntries.first.mediaId, 100);

      final started = await vm.startEntry(planningEntry);
      expect(started.status, MediaListStatus.current);
      expect(vm.findEntry(100)?.status, MediaListStatus.current);

      final restored = await vm.restoreEntry(planningEntry);
      // Finishing a title fills its end date on AniList: undoing clears it.
      expect(mediaRepo.lastCompletedAt, FuzzyDate.empty);
      expect(restored.status, MediaListStatus.planning);

      final incremented = await vm.incrementProgress(planningEntry);
      expect(incremented.status, MediaListStatus.current);
      expect(incremented.progress, 1);
    },
  );

  test(
    'MyListViewModel keeps both:true load alive on type switch and preserves local +1 edit',
    () async {
      final mediaRepo = RaceFakeMediaRepository();
      mediaRepo.animeCompleter = Completer<List<MediaListEntry>>();
      mediaRepo.mangaCompleter = Completer<List<MediaListEntry>>();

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

      final vm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );
      final bothFuture = vm.loadLists(both: true);

      // Switching type while loadLists(both: true) is in-flight must not re-fetch.
      vm.setSelectedType(MediaType.manga);
      expect(mediaRepo.userListCalls, 2);

      // Perform a local save while loadLists is still in-flight.
      await vm.saveEntry(
        entryId: 10,
        mediaId: 50,
        status: MediaListStatus.current,
        progress: 7,
      );

      mediaRepo.animeCompleter!.complete([
        const MediaListEntry(
          id: 10,
          mediaId: 50,
          status: MediaListStatus.current,
          score: 0,
          progress: 3,
          media: Media(
            id: 50,
            type: MediaType.anime,
            title: MediaTitle(userPreferred: 'Frieren'),
          ),
        ),
      ]);
      mediaRepo.mangaCompleter!.complete(const []);
      await bothFuture;

      expect(vm.findEntry(50)?.progress, 7);

      vm.dispose();
      authVm.dispose();
      graphql.close();
    },
  );

  test(
    'MyListViewModel serializes saveEntry after in-flight incrementProgress',
    () async {
      final mediaRepo = RaceFakeMediaRepository();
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

      final vm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );
      const entry = MediaListEntry(
        id: 10,
        mediaId: 50,
        status: MediaListStatus.current,
        score: 7,
        progress: 2,
        media: Media(
          id: 50,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'Frieren'),
          episodes: 28,
        ),
      );

      final firstSave = Completer<MediaListEntry>();
      mediaRepo.saveCompleter = firstSave;
      final plusOneFuture = vm.incrementProgress(entry);

      // Enqueue saveEntry while +1 is in-flight; it must run AFTER +1 settles.
      final editFuture = vm.saveEntry(
        entryId: 10,
        mediaId: 50,
        status: MediaListStatus.completed,
        progress: 28,
        score: 9,
      );

      firstSave.complete(entry.copyWith(progress: 3));
      mediaRepo.saveCompleter = null;
      await Future.wait([plusOneFuture, editFuture]);

      expect(vm.findEntry(50)?.progress, 28);
      expect(vm.findEntry(50)?.status, MediaListStatus.completed);

      vm.dispose();
      authVm.dispose();
      graphql.close();
    },
  );

  test('keeps the layout for the next launch, not the order', () async {
    MyListViewModel launch() => MyListViewModel(
      mediaRepository: FakeMediaRepository(),
      authViewModel: AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      ),
      preferences: ListPreferencesRepository(storage: AuthStorageService()),
    );
    launch()
      ..setViewMode(ListViewMode.grid)
      ..setSortOption(ListSortOption.score);
    await pumpEventQueue();

    final next = launch();
    await pumpEventQueue();
    expect(next.viewMode, ListViewMode.grid);
    expect(next.sortOption, ListSortOption.updated);
  });

  test('each list opens in the default picked for it in settings', () async {
    MyListViewModel launch() => MyListViewModel(
      mediaRepository: FakeMediaRepository(),
      authViewModel: AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      ),
      preferences: ListPreferencesRepository(storage: AuthStorageService()),
    );
    final first = launch();
    await pumpEventQueue();
    // Watching is on screen in its default: a new default applies at once.
    first.setDefaultSort(MediaListStatus.current, ListSortOption.title);
    expect(first.sortOption, ListSortOption.title);
    expect(first.sortAscending, isTrue);
    first.setDefaultSort(MediaListStatus.completed, ListSortOption.completion);
    await pumpEventQueue();

    final next = launch();
    await pumpEventQueue();
    expect(next.sortOption, ListSortOption.title);
    next.setSelectedStatus(MediaListStatus.completed);
    expect(next.sortOption, ListSortOption.completion);
    next.setSelectedStatus(MediaListStatus.paused);
    expect(next.sortOption, ListSortOption.remaining);
    expect(next.sortAscending, isTrue);
  });

  test('another list opens in its own default order', () {
    final vm = MyListViewModel(
      mediaRepository: FakeMediaRepository(),
      authViewModel: AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      ),
    )..setSelectedStatus(MediaListStatus.completed);
    vm.setSortOption(ListSortOption.score);
    expect(vm.sortOption, ListSortOption.score);

    vm.setSortOption(ListSortOption.updated);
    vm.setSelectedStatus(MediaListStatus.current);
    expect(vm.sortOption, ListSortOption.updated);
    expect(vm.sortAscending, isFalse);
    vm.setSelectedStatus(MediaListStatus.completed);
    expect(vm.sortOption, ListSortOption.score);

    vm
      ..setSortOption(ListSortOption.title)
      ..selectCustomList('Favorites');
    // Custom lists and All mix statuses: best scored first.
    expect(vm.sortOption, ListSortOption.score);
    vm.setSelectedStatus(null);
    expect(vm.sortOption, ListSortOption.score);
    vm.setDefaultSort(null, ListSortOption.title);
    expect(vm.sortOption, ListSortOption.title);
    expect(vm.sortAscending, isTrue);
    vm.dispose();
  });

  test('shows the swipe hint until it is learned, then never again', () async {
    MyListViewModel launch() => MyListViewModel(
      mediaRepository: FakeMediaRepository(),
      authViewModel: AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      ),
      preferences: ListPreferencesRepository(storage: AuthStorageService()),
    );
    final first = launch();
    expect(first.showsSuggestionSwipeHint, isFalse);
    await pumpEventQueue();
    expect(first.showsSuggestionSwipeHint, isTrue);
    first.learnSuggestionSwipe();
    expect(first.showsSuggestionSwipeHint, isFalse);
    await pumpEventQueue();

    final next = launch();
    await pumpEventQueue();
    expect(next.showsSuggestionSwipeHint, isFalse);
  });

  test('shows one of their own lists and filters out genres', () async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    MediaListEntry entry(int id, MediaListStatus status, List<String> lists) =>
        sampleEntry(id: id, status: status).copyWith(customLists: lists);
    final repo = FakeMediaRepository()
      ..userListBuilder = (_, type) => type == MediaType.anime
          ? [
              entry(1, MediaListStatus.current, const ['Classics']),
              entry(2, MediaListStatus.completed, const ['Classics']),
              entry(3, MediaListStatus.current, const []),
            ]
          : const [];
    final vm = MyListViewModel(mediaRepository: repo, authViewModel: authVm);
    await vm.loadLists();

    expect(vm.customListCounts, {'Classics': 2});
    vm.selectCustomList('Classics');
    expect(vm.selectedStatus, isNull);
    expect(vm.filteredEntries.map((e) => e.id), unorderedEquals([1, 2]));
    vm.setSelectedStatus(MediaListStatus.current);
    expect(vm.customList, isNull);
    expect(vm.filteredEntries.map((e) => e.id), unorderedEquals([1, 3]));

    vm.applyFilters(
      quickFilter: ListQuickFilter.all,
      excludedGenres: const {'Action'},
    );
    expect(vm.hasActiveFilters, isTrue);
    expect(vm.filteredEntries, isEmpty);
    vm.clearFilters();
    expect(vm.excludedGenres, isEmpty);
  });
}
