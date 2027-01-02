import 'dart:async';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/search_history_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/search_suggestions.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('DiscoverViewModel does not skip page when pagination fails', () async {
    final authRepo = FakeAuthRepository();
    final authVm = AuthViewModel(
      authRepository: authRepo,
      enableDeepLinks: false,
    );
    await authVm.initialize();

    final mediaRepo = FakeMediaRepository();
    final vm = DiscoverViewModel(
      mediaRepository: mediaRepo,
      searchHistoryRepository: SearchHistoryRepository(
        storage: AuthStorageService(),
      ),
    );

    await vm.updateFilter(const DiscoverFilter(search: 'frieren'));
    expect(vm.searchResults.length, 1);
    expect(mediaRepo.lastDiscoverPage, 1);

    mediaRepo.failNextDiscover = true;
    await vm.runSearch(resetPage: false);
    expect(vm.searchError, isNotNull);

    await vm.runSearch(resetPage: false);
    expect(mediaRepo.lastDiscoverPage, 2);
    expect(vm.searchResults.length, 2);
  });

  test(
    'DiscoverViewModel isolates scheduleError, clears searchResults when the type filter changes, and cancels in-flight search on showcase return',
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

      final vm = DiscoverViewModel(
        mediaRepository: mediaRepo,
        searchHistoryRepository: SearchHistoryRepository(
          storage: AuthStorageService(),
        ),
      );
      mediaRepo.searchCompleter = Completer<MediaPageResult>();

      final searchFuture = vm.updateFilter(
        const DiscoverFilter(search: 'frieren'),
      );
      expect(vm.isSearching, isTrue);

      // Returning to showcase must cancel the in-flight search.
      await vm.updateFilter(const DiscoverFilter());
      expect(vm.isSearching, isFalse);
      mediaRepo.searchCompleter!.complete(
        const MediaPageResult(
          items: [
            Media(
              id: 99,
              type: MediaType.anime,
              title: MediaTitle(userPreferred: 'Stale'),
            ),
          ],
          hasNextPage: false,
          currentPage: 1,
        ),
      );
      await searchFuture;
      expect(vm.searchResults, isEmpty);

      // Another type clears searchResults immediately.
      mediaRepo.searchCompleter = null;
      await vm.updateFilter(const DiscoverFilter(search: 'frieren'));
      expect(vm.searchResults, hasLength(1));
      final typeSwitch = vm.updateFilter(
        vm.filter.copyWith(type: MediaType.manga),
      );
      expect(vm.searchResults, isEmpty);
      await typeSwitch;

      // Schedule errors stay isolated in scheduleError.
      mediaRepo.throwSchedule = true;
      await vm.loadAiringSchedule();
      expect(vm.scheduleError, isNotNull);
      expect(vm.searchError, isNull);
      expect(vm.showcaseError, isNull);

      vm.dispose();
      authVm.dispose();
      graphql.close();
    },
  );

  test('the showcase mixes anime and manga in three requests', () async {
    final mediaRepo = FakeMediaRepository();
    final vm = DiscoverViewModel(
      mediaRepository: mediaRepo,
      searchHistoryRepository: SearchHistoryRepository(
        storage: AuthStorageService(),
      ),
    );
    addTearDown(vm.dispose);

    await vm.loadShowcase();
    // Trending, top rated and the season, none asking for a type.
    expect(mediaRepo.discoverTypes, [null, null, null]);

    // The type is a filter of the search; clearing it costs nothing.
    await vm.updateFilter(const DiscoverFilter(type: MediaType.manga));
    expect(vm.filter.isSearch, isTrue);
    expect(vm.filter.pickCount, 1);
    expect(mediaRepo.discoverTypes.last, MediaType.manga);
    expect(mediaRepo.discoverCalls, 4);
    await vm.updateFilter(const DiscoverFilter());
    expect(vm.filter.type, isNull);
    expect(vm.trending, isNotEmpty);
    expect(mediaRepo.discoverCalls, 4);
  });

  group('because you liked', () {
    test(
      'loads once per anchor, leaves the anchor out, clears on null',
      () async {
        final repo = _SuggestingMediaRepository();
        final vm = DiscoverViewModel(
          mediaRepository: repo,
          searchHistoryRepository: SearchHistoryRepository(
            storage: AuthStorageService(),
          ),
        );
        final anchor = _media(1, 'Frieren');
        await vm.loadBecauseYouLiked(anchor);
        await vm.loadBecauseYouLiked(anchor);
        expect(repo.recommendationCalls, 1);
        expect(vm.likedAnchor?.id, 1);
        expect(vm.becauseYouLiked.map((m) => m.id), [3]);

        await vm.loadBecauseYouLiked(null);
        expect(vm.likedAnchor, isNull);
        expect(vm.becauseYouLiked, isEmpty);
        vm.dispose();
      },
    );

    test('a failed read hides the row and waits before retrying', () async {
      final repo = _SuggestingMediaRepository()..throwRateLimit = true;
      final vm = DiscoverViewModel(
        mediaRepository: repo,
        searchHistoryRepository: SearchHistoryRepository(
          storage: AuthStorageService(),
        ),
      );
      await vm.loadBecauseYouLiked(_media(1, 'Frieren'));
      await vm.loadBecauseYouLiked(_media(1, 'Frieren'));
      expect(repo.recommendationCalls, 1);
      expect(vm.likedAnchor, isNull);
      vm.dispose();
    });
  });

  group('search suggestions and history', () {
    late _SuggestingMediaRepository mediaRepo;
    late DiscoverViewModel vm;

    setUp(() {
      mediaRepo = _SuggestingMediaRepository();
      vm = DiscoverViewModel(
        mediaRepository: mediaRepo,
        searchHistoryRepository: SearchHistoryRepository(
          storage: AuthStorageService(),
        ),
      );
    });

    tearDown(() => vm.dispose());

    test('short texts clear suggestions without asking AniList', () async {
      await vm.fetchSuggestions('fr');
      expect(vm.suggestions, isEmpty);
      expect(mediaRepo.suggestionCalls, 0);
    });

    test('only the latest suggestion request is shown', () async {
      final slow = Completer<List<Media>>();
      mediaRepo.pending['fri'] = slow;
      final first = vm.fetchSuggestions('fri');
      await vm.fetchSuggestions('frieren');
      slow.complete([_media(1, 'Old')]);
      await first;
      expect(vm.suggestionQuery, 'frieren');
      expect(vm.suggestions.media.single.title.userPreferred, 'frieren');
      expect(vm.isLoadingSuggestions, isFalse);
    });

    test(
      'keeps one lookup on the wire and then asks for the latest text',
      () async {
        final slow = Completer<List<Media>>();
        mediaRepo.pending['fri'] = slow;
        final first = vm.fetchSuggestions('fri');
        await vm.fetchSuggestions('frie');
        await vm.fetchSuggestions('frieren');
        expect(mediaRepo.suggestionCalls, 1);
        slow.complete(const []);
        await first;
        expect(mediaRepo.suggestionCalls, 2);
        expect(mediaRepo.lastSuggestionSearch, 'frieren');
        expect(vm.suggestions.media.single.title.userPreferred, 'frieren');
        expect(vm.isLoadingSuggestions, isFalse);
      },
    );

    test('a tight quota hides suggestions without an error', () async {
      mediaRepo.throwRateLimit = true;
      await vm.fetchSuggestions('frieren');
      expect(vm.suggestions, isEmpty);
      expect(vm.suggestionsError, isNull);
      expect(vm.isLoadingSuggestions, isFalse);
      expect(vm.suggestionsPaused, isTrue);

      mediaRepo.throwRateLimit = false;
      await vm.fetchSuggestions('frieren 2');
      expect(vm.suggestionsPaused, isFalse);
    });

    test('submitting runs the search and records it', () async {
      await vm.submitSearch('  Frieren ');
      expect(vm.filter.search, 'Frieren');
      expect(vm.recentSearches, ['Frieren']);
      expect(vm.suggestions, isEmpty);

      await vm.removeRecentSearch('Frieren');
      expect(vm.recentSearches, isEmpty);
    });

    test('a search closed right after it is submitted stays closed', () async {
      final submitted = vm.submitSearch('Frieren');
      await vm.updateFilter(const DiscoverFilter());
      await submitted;
      expect(vm.filter.isSearch, isFalse);
      expect(vm.searchResults, isEmpty);
      expect(vm.recentSearches, ['Frieren']);
    });
  });
}

Media _media(int id, String title) => Media.fromJson({
  'id': id,
  'title': {'userPreferred': title},
});

class _SuggestingMediaRepository extends FakeMediaRepository {
  int suggestionCalls = 0;
  String? lastSuggestionSearch;
  bool throwRateLimit = false;
  final Map<String, Completer<List<Media>>> pending = {};
  int recommendationCalls = 0;

  @override
  Future<List<Media>> recommendationsFor(int mediaId, {int perPage = 25}) {
    recommendationCalls++;
    if (throwRateLimit) {
      throw const AniListException(AniListErrorCode.rateLimited);
    }
    return Future.value([
      _media(mediaId, 'Itself'),
      _media(3, 'Dungeon Meshi'),
    ]);
  }

  @override
  Future<SearchSuggestions> searchSuggestions(
    String search, {
    required MediaType? type,
    int perPage = 6,
    int characterCount = 4,
  }) {
    suggestionCalls++;
    lastSuggestionSearch = search;
    if (throwRateLimit) {
      throw const AniListException(AniListErrorCode.rateLimited);
    }
    final completer = pending.remove(search);
    if (completer != null) {
      return completer.future.then((media) => SearchSuggestions(media: media));
    }
    return Future.value(SearchSuggestions(media: [_media(2, search)]));
  }
}
