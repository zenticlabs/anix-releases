import 'dart:async';
import 'dart:math';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/year_range.dart';
import 'package:anix/domain/utils/tag_filter.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/discover/view_models/discover_filter.dart';
import 'package:flutter/foundation.dart';

/// What the grid is of: an Explore row ("See all"), or the titles of a genre
/// or with a tag.
enum DiscoverBrowseKind { trending, season, topRated, genre, tag }

/// Every title of one Explore row, genre or tag, page by page: a search that starts with
/// the row's order (and season) and can be narrowed by text and filters.
/// A one-season search steps to the seasons before and after.
class DiscoverBrowseViewModel extends ChangeNotifier with SafeChangeNotifier {
  DiscoverBrowseViewModel({
    required this._mediaRepository,
    required this.kind,
    required MediaType type,
    this.name = '',
    DateTime? now,
    List<Media> initialItems = const [],
  }) : initialFilter = filterFor(kind, type, now ?? DateTime.now(), name: name),
       _items = initialItems {
    _filter = initialFilter;
  }

  final MediaRepository _mediaRepository;
  final DiscoverBrowseKind kind;

  /// The genre or tag, as AniList calls it.
  final String name;

  /// The row's own search; "Clear" in the filters goes back to it.
  final DiscoverFilter initialFilter;

  static DiscoverFilter filterFor(
    DiscoverBrowseKind kind,
    MediaType type,
    DateTime now, {
    String name = '',
  }) => switch (kind) {
    DiscoverBrowseKind.trending => DiscoverFilter(type: type),
    DiscoverBrowseKind.topRated => DiscoverFilter(
      type: type,
      sort: 'SCORE_DESC',
    ),
    DiscoverBrowseKind.season => DiscoverFilter(
      type: type,
      sort: 'POPULARITY_DESC',
      season: MediaSeason.fromMonth(now.month),
      years: YearRange.single(now.year),
    ),
    DiscoverBrowseKind.genre => DiscoverFilter(
      type: type,
      sort: 'POPULARITY_DESC',
      genres: [name],
    ),
    DiscoverBrowseKind.tag => DiscoverFilter(
      type: type,
      sort: 'POPULARITY_DESC',
      tags: TagFilter(included: {name}),
    ),
  };

  static const int perPage = 24;

  /// How long typing and season steps wait for more before loading.
  static const Duration searchDelay = Duration(milliseconds: 700);
  static const Duration seasonStepDelay = Duration(milliseconds: 350);

  /// How long scrolling waits after a page was skipped for lack of quota.
  static const Duration autoLoadPause = Duration(seconds: 10);

  late DiscoverFilter _filter;
  DiscoverFilter get filter => _filter;

  MediaType get type => _filter.type;

  /// The genres and tags searched for, the one the page opened with first.
  List<String> get pickedThemes {
    final picked = [..._filter.genres, ..._filter.tags.included];
    return [
      if (picked.contains(name)) name,
      ...picked.where((theme) => theme != name),
    ];
  }

  /// One season of one year: the header steps through seasons.
  bool get isOneSeason =>
      _filter.season != null && (_filter.years?.isSingle ?? false);

  /// Filters other than the row's own (the text, and the season the
  /// arrows step to, aside), for the dot on the filter button.
  bool get hasChangedFilters {
    var shown = _filter.copyWith(search: '');
    if (isOneSeason && initialFilter.season != null) {
      shown = shown.copyWith(
        season: initialFilter.season,
        years: initialFilter.years,
      );
    }
    return !_sameFilters(shown, initialFilter);
  }

  /// How many filters the user added to the row's own.
  int get changedFilterCount => hasChangedFilters
      ? max(1, _filter.pickCount - initialFilter.pickCount)
      : 0;

  List<Media> _items;
  List<Media> get items => _items;

  int _itemsVersion = 0;

  /// Changes each time a new search replaces the items, for a fade.
  int get itemsVersion => _itemsVersion;

  int _page = 0;
  bool _hasNextPage = false;
  bool get hasNextPage => _hasNextPage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Object? _error;
  Object? get error => _error;

  int _requestId = 0;
  bool _onTheWire = false;
  bool _reloadPending = false;
  Timer? _reloadTimer;
  DateTime? _autoPausedAt;

  /// Loads the first page of [filter] again (over the items shown).
  Future<void> load({bool forceRefresh = false}) {
    _reloadTimer?.cancel();
    return _fetch(page: 1, forceRefresh: forceRefresh);
  }

  /// The next page; [auto] when scrolling asked for it, so it is skipped
  /// rather than queued when the quota is tight.
  Future<void> loadMore({bool auto = false}) async {
    if (_isLoading || !_hasNextPage) return;
    final pausedAt = _autoPausedAt;
    if (auto &&
        pausedAt != null &&
        DateTime.now().difference(pausedAt) < autoLoadPause) {
      return;
    }
    await _fetch(page: _page + 1, optional: auto);
  }

  /// Narrows the search to [text], once typing pauses.
  void setSearch(String text) {
    if (text.trim() == _filter.search.trim()) return;
    _filter = _filter.copyWith(search: text.trim());
    _scheduleReload(searchDelay);
  }

  void applyFilter(DiscoverFilter filter) {
    _filter = filter.copyWith(search: _filter.search);
    _scheduleReload(Duration.zero);
  }

  /// Moves to the previous ([step] -1) or next (+1) season. Taps in a row
  /// only load the season they end on; the items shown stay until then.
  void stepSeason(int step) {
    final season = _filter.season;
    final years = _filter.years;
    if (season == null || years == null) return;
    var index = season.index + step;
    var year = years.from;
    if (index < 0) {
      index = MediaSeason.values.length - 1;
      year--;
    } else if (index >= MediaSeason.values.length) {
      index = 0;
      year++;
    }
    _filter = _filter.copyWith(
      season: MediaSeason.values[index],
      years: YearRange.single(year),
    );
    _scheduleReload(seasonStepDelay);
  }

  void _scheduleReload(Duration delay) {
    _isLoading = true;
    _error = null;
    notifyListeners();
    _reloadTimer?.cancel();
    _reloadTimer = Timer(delay, () => unawaited(_fetch(page: 1)));
  }

  Future<void> _fetch({
    required int page,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    // One request on the wire: a new search waits for it, then runs once.
    if (_onTheWire) {
      if (page == 1) _reloadPending = true;
      return;
    }
    final requestId = ++_requestId;
    final snapshot = _filter;
    _onTheWire = true;
    _isLoading = true;
    _error = null;
    notifyListeners();
    var stale = false;
    try {
      final oneSeason = isOneSeason;
      final result = await _mediaRepository.discoverMedia(
        page: page,
        perPage: perPage,
        type: snapshot.type,
        search: snapshot.search,
        genres: snapshot.genres,
        excludedGenres: snapshot.excludedGenres,
        tags: snapshot.tags,
        formats: snapshot.formats,
        status: snapshot.status,
        season: snapshot.season,
        // One season goes by its own year (winter starts in December).
        seasonYear: oneSeason ? snapshot.years!.from : null,
        years: oneSeason ? null : snapshot.years,
        sort: [snapshot.sort],
        forceRefresh: forceRefresh,
        optional: optional,
      );
      stale = requestId != _requestId || !identical(snapshot, _filter);
      if (stale) return;
      _autoPausedAt = null;
      _page = page;
      if (page == 1) {
        _items = result.items;
        _itemsVersion++;
      } else {
        final shown = _items.map((m) => m.id).toSet();
        _items = [
          ..._items,
          ...result.items.where((m) => !shown.contains(m.id)),
        ];
      }
      _hasNextPage = result.hasNextPage;
    } catch (e) {
      stale = requestId != _requestId || !identical(snapshot, _filter);
      if (stale) return;
      if (optional &&
          e is AniListException &&
          e.code == AniListErrorCode.rateLimited) {
        _autoPausedAt = DateTime.now();
      } else {
        _error = e;
      }
    } finally {
      _onTheWire = false;
      if (_reloadPending || stale) {
        _reloadPending = false;
        if (_reloadTimer?.isActive != true) unawaited(_fetch(page: 1));
      } else {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  static bool _sameFilters(DiscoverFilter a, DiscoverFilter b) =>
      a.type == b.type &&
      a.search == b.search &&
      listEquals(a.genres, b.genres) &&
      listEquals(a.excludedGenres, b.excludedGenres) &&
      a.tags == b.tags &&
      listEquals(a.formats, b.formats) &&
      a.status == b.status &&
      a.season == b.season &&
      a.years == b.years &&
      a.sort == b.sort;

  @override
  void dispose() {
    _reloadTimer?.cancel();
    super.dispose();
  }

  /// Every tag there is, for the filters.
  Future<List<String>> loadTags() => _mediaRepository.getTagNames();
}
