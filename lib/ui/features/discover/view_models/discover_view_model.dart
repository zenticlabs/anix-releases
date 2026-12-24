import 'dart:async';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/search_history_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/one_per_series.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/discover/view_models/discover_filter.dart';
import 'package:anix/ui/features/discover/view_models/discover_suggestions.dart';
import 'package:flutter/foundation.dart';

export 'package:anix/ui/features/discover/view_models/discover_filter.dart';

class DiscoverViewModel extends ChangeNotifier
    with SafeChangeNotifier, DiscoverSuggestions {
  DiscoverViewModel({
    required this._mediaRepository,
    required this._searchHistoryRepository,
  });

  final MediaRepository _mediaRepository;
  final SearchHistoryRepository _searchHistoryRepository;

  /// Shortest text that asks AniList for suggestions.
  static const int minSuggestionLength = minSuggestionTextLength;

  @override
  MediaRepository get suggestionsRepository => _mediaRepository;

  @override
  MediaType get suggestionsType => _filter.type;

  List<String> _recentSearches = const [];

  /// The user's last searches, newest first (stored on the device).
  List<String> get recentSearches => _recentSearches;

  List<Media> _trending = const [];
  List<Media> get trending => _trending;

  List<Media> _seasonal = const [];
  List<Media> get seasonal => _seasonal;

  List<Media> _topRated = const [];
  List<Media> get topRated => _topRated;

  List<Media> _searchResults = const [];
  List<Media> get searchResults => _searchResults;

  Media? _likedAnchor;

  /// The title [becauseYouLiked] was picked for; null until it arrives.
  Media? get likedAnchor => _likedAnchor;

  List<Media> _becauseYouLiked = const [];

  /// What AniList users recommend to fans of [likedAnchor].
  List<Media> get becauseYouLiked => _becauseYouLiked;

  int? _pendingAnchorId;
  int _likedRequestId = 0;

  List<AiringScheduleItem> _airingSchedule = const [];
  List<AiringScheduleItem> get airingSchedule => _airingSchedule;

  /// The day [airingSchedule] starts on; another one loads it again.
  DateTime? _scheduleDay;

  DiscoverFilter _filter = const DiscoverFilter();
  DiscoverFilter get filter => _filter;

  int _searchPage = 1;
  DateTime? _autoPausedAt;
  bool _hasNextSearchPage = false;
  bool get hasNextSearchPage => _hasNextSearchPage;

  int _showcaseRequestId = 0;
  int _searchRequestId = 0;
  int _scheduleRequestId = 0;

  bool _isLoadingHome = false;
  bool get isLoadingHome => _isLoadingHome;

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  bool _isLoadingSchedule = false;
  bool get isLoadingSchedule => _isLoadingSchedule;

  Object? _showcaseError;
  Object? _searchError;
  Object? _scheduleError;

  Object? get showcaseError => _showcaseError;
  Object? get searchError => _searchError;
  Object? get scheduleError => _scheduleError;

  MediaSeason get currentSeason => MediaSeason.fromMonth(DateTime.now().month);
  int get currentYear => DateTime.now().year;

  /// How long a type's showcase is reused before it's reloaded (quietly,
  /// over the shown lists).
  static const Duration showcaseMaxAge = Duration(minutes: 30);

  final Map<MediaType, _Showcase> _showcases = {};

  Future<void> loadShowcase({bool force = false}) async {
    final targetType = _filter.type;
    final saved = _showcases[targetType];
    if (!force &&
        saved != null &&
        DateTime.now().difference(saved.loadedAt) < showcaseMaxAge) {
      return;
    }

    final requestId = ++_showcaseRequestId;
    _isLoadingHome = true;
    _showcaseError = null;
    notifyListeners();
    if (saved == null) unawaited(_showSavedShowcase(targetType, requestId));

    try {
      // The season spotlight is anime-only.
      final withSeason = targetType == MediaType.anime;
      final results = await Future.wait([
        _mediaRepository.discoverMedia(
          perPage: 15,
          type: targetType,
          sort: const ['TRENDING_DESC'],
          forceRefresh: force,
        ),
        _mediaRepository.discoverMedia(
          perPage: 15,
          type: targetType,
          sort: const ['SCORE_DESC'],
          forceRefresh: force,
        ),
        if (withSeason)
          _mediaRepository.discoverMedia(
            perPage: 15,
            season: currentSeason,
            seasonYear: currentYear,
            sort: const ['POPULARITY_DESC'],
            forceRefresh: force,
          ),
      ]);

      if (requestId != _showcaseRequestId) return;
      final showcase = _Showcase(
        trending: results[0].items,
        topRated: results[1].items,
        seasonal: withSeason ? results[2].items : const [],
        loadedAt: DateTime.now(),
      );
      _showcases[targetType] = showcase;
      _show(showcase);
    } catch (e) {
      if (requestId != _showcaseRequestId) return;
      _showcaseError = e;
    } finally {
      if (requestId == _showcaseRequestId) {
        _isLoadingHome = false;
        notifyListeners();
      }
    }
  }

  /// Shows what [type] showed in an earlier launch until the fresh lists
  /// arrive.
  Future<void> _showSavedShowcase(MediaType type, int requestId) async {
    final saved = await _savedShowcase(type);
    if (requestId != _showcaseRequestId ||
        _showcases[type] != null ||
        saved == null) {
      return;
    }
    _show(saved);
    notifyListeners();
  }

  Future<_Showcase?> _savedShowcase(MediaType type) async {
    Future<MediaPageResult?> saved(String sort, {bool inSeason = false}) =>
        _mediaRepository.savedDiscoverMedia(
          perPage: 15,
          type: type,
          season: inSeason ? currentSeason : null,
          seasonYear: inSeason ? currentYear : null,
          sort: [sort],
        );
    final results = await Future.wait([
      saved('TRENDING_DESC'),
      saved('SCORE_DESC'),
      if (type == MediaType.anime) saved('POPULARITY_DESC', inSeason: true),
    ]);
    if (results.contains(null)) return null;
    return _Showcase(
      trending: results[0]!.items,
      topRated: results[1]!.items,
      seasonal: results.length > 2 ? results[2]!.items : const [],
      loadedAt: DateTime.now(),
    );
  }

  void _show(_Showcase? showcase) {
    _trending = showcase?.trending ?? const [];
    _seasonal = showcase?.seasonal ?? const [];
    _topRated = showcase?.topRated ?? const [];
  }

  /// Switches anime/manga. A showcase already loaded for the type comes
  /// back at once, without a request (or a skeleton).
  Future<void> setMediaType(MediaType type) async {
    if (_filter.type == type) return;
    final requestId = ++_showcaseRequestId;
    _isLoadingHome = false;
    final isSearching =
        _filter.hasActiveFilters || _filter.sort != const DiscoverFilter().sort;
    var showcase = _showcases[type];
    if (showcase == null && !isSearching) {
      // What is on screen stays while the saved one is read: no skeleton for
      // a blink.
      showcase = await _savedShowcase(type);
      if (requestId != _showcaseRequestId) return;
    }
    _filter = _filter.copyWith(type: type, formats: const []);
    cancelSuggestions();
    _show(showcase);
    _searchResults = const [];
    _searchPage = 1;
    _hasNextSearchPage = false;
    _searchError = null;
    _showcaseError = null;
    notifyListeners();
    if (_filter.hasActiveFilters || _filter.sort != 'TRENDING_DESC') {
      await runSearch();
    } else {
      await loadShowcase();
    }
  }

  Future<void> updateFilter(DiscoverFilter newFilter) async {
    _filter = newFilter;
    if (_filter.hasActiveFilters || _filter.sort != 'TRENDING_DESC') {
      notifyListeners();
      await runSearch();
    } else {
      _searchRequestId++;
      _isSearching = false;
      _searchResults = const [];
      _searchPage = 1;
      _hasNextSearchPage = false;
      _searchError = null;
      notifyListeners();
      await loadShowcase();
    }
  }

  Future<void> clearFilters() async {
    _searchRequestId++;
    _filter = DiscoverFilter(type: _filter.type);
    _searchResults = const [];
    _searchPage = 1;
    _hasNextSearchPage = false;
    _isSearching = false;
    _searchError = null;
    notifyListeners();
    await loadShowcase();
  }

  /// Runs the search for [filter]; `resetPage: false` loads the next page,
  /// skipped (not queued) when [auto] (asked by scrolling) and the quota is
  /// tight.
  Future<void> runSearch({
    bool resetPage = true,
    bool forceRefresh = false,
    bool auto = false,
  }) async {
    if (!resetPage && (_isSearching || !_hasNextSearchPage)) return;
    final pausedAt = _autoPausedAt;
    if (auto &&
        pausedAt != null &&
        DateTime.now().difference(pausedAt) < const Duration(seconds: 10)) {
      return;
    }
    final nextPage = resetPage ? 1 : _searchPage + 1;
    final requestId = ++_searchRequestId;
    final filterSnapshot = _filter;

    if (resetPage && !forceRefresh) {
      _searchResults = const [];
      _hasNextSearchPage = false;
    }
    _isSearching = true;
    _searchError = null;
    notifyListeners();

    try {
      final pageResult = await _mediaRepository.discoverMedia(
        page: nextPage,
        perPage: 24,
        type: filterSnapshot.type,
        search: filterSnapshot.search,
        genres: filterSnapshot.genres,
        excludedGenres: filterSnapshot.excludedGenres,
        tags: filterSnapshot.tags,
        formats: filterSnapshot.formats,
        status: filterSnapshot.status,
        season: filterSnapshot.season,
        years: filterSnapshot.years,
        sort: [filterSnapshot.sort],
        forceRefresh: forceRefresh,
        optional: auto,
      );

      if (requestId != _searchRequestId) return;
      _autoPausedAt = null;
      _searchPage = nextPage;
      _searchResults = resetPage
          ? pageResult.items
          : pageResult.after(_searchResults, (media) => media.id);
      _hasNextSearchPage = pageResult.hasNextPage;
    } catch (e) {
      if (requestId != _searchRequestId) return;
      if (auto &&
          e is AniListException &&
          e.code == AniListErrorCode.rateLimited) {
        _autoPausedAt = DateTime.now();
      } else {
        _searchError = e;
      }
    } finally {
      if (requestId == _searchRequestId) {
        _isSearching = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadRecentSearches() async {
    try {
      _recentSearches = await _searchHistoryRepository.load();
      notifyListeners();
    } catch (_) {
      // The history is a convenience: a storage failure just hides it.
    }
  }

  Future<void> removeRecentSearch(String query) async {
    _recentSearches = [
      for (final q in _recentSearches)
        if (q != query) q,
    ];
    notifyListeners();
    try {
      _recentSearches = await _searchHistoryRepository.remove(query);
    } catch (_) {}
  }

  Future<void> clearRecentSearches() async {
    _recentSearches = const [];
    notifyListeners();
    try {
      await _searchHistoryRepository.clear();
    } catch (_) {}
  }

  /// Runs the full search for [text] and remembers it in the history.
  Future<void> submitSearch(String text) async {
    final query = text.trim();
    cancelSuggestions();
    if (query.isNotEmpty) {
      try {
        _recentSearches = await _searchHistoryRepository.add(query);
      } catch (_) {}
    }
    if (query == _filter.search.trim() && _searchResults.isNotEmpty) {
      notifyListeners();
      return;
    }
    await updateFilter(_filter.copyWith(search: query));
  }

  DateTime? _likedFailedAt;

  /// Loads what fans of [anchor] are recommended (one optional read, kept
  /// for the same anchor); null clears the row. A failed read hides the row
  /// and waits a minute before trying again.
  Future<void> loadBecauseYouLiked(Media? anchor) async {
    if (anchor?.id == _pendingAnchorId) return;
    final failedAt = _likedFailedAt;
    if (anchor != null &&
        failedAt != null &&
        DateTime.now().difference(failedAt) < const Duration(minutes: 1)) {
      return;
    }
    final requestId = ++_likedRequestId;
    _pendingAnchorId = anchor?.id;
    if (_likedAnchor != null) {
      _likedAnchor = null;
      _becauseYouLiked = const [];
      notifyListeners();
    }
    if (anchor == null) return;
    try {
      final items = await _mediaRepository.recommendationsFor(anchor.id);
      if (requestId != _likedRequestId) return;
      _likedFailedAt = null;
      _likedAnchor = anchor;
      _becauseYouLiked = onePerSeries(items, except: anchor);
      notifyListeners();
    } catch (_) {
      // A suggestion: a failed or skipped read just leaves the row out.
      if (requestId != _likedRequestId) return;
      _pendingAnchorId = null;
      _likedFailedAt = DateTime.now();
    }
  }

  Future<void> loadAiringSchedule({bool force = false}) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (!force && (_isLoadingSchedule || _scheduleDay == today)) return;

    final requestId = ++_scheduleRequestId;
    _isLoadingSchedule = true;
    _scheduleError = null;
    notifyListeners();
    try {
      final items = await _mediaRepository.getWeeklyAiringSchedule(
        forceRefresh: force,
      );
      if (requestId != _scheduleRequestId) return;
      _airingSchedule = items;
      _scheduleDay = today;
    } catch (e) {
      if (requestId != _scheduleRequestId) return;
      _scheduleError = e;
    } finally {
      if (requestId == _scheduleRequestId) {
        _isLoadingSchedule = false;
        notifyListeners();
      }
    }
  }

  /// Every tag there is, for the filters.
  Future<List<String>> loadTags() => _mediaRepository.getTagNames();
}

class _Showcase {
  const _Showcase({
    required this.trending,
    required this.seasonal,
    required this.topRated,
    required this.loadedAt,
  });

  final List<Media> trending;
  final List<Media> seasonal;
  final List<Media> topRated;
  final DateTime loadedAt;
}
