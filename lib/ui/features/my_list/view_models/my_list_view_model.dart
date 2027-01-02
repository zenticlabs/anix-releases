import 'dart:async';

import 'package:anix/data/repositories/list_preferences_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/planned_suggestions.dart';
import 'package:anix/ui/core/utils/list_filtering.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/finished_titles.dart';
import 'package:anix/ui/features/my_list/view_models/list_edits.dart';
import 'package:anix/ui/features/my_list/view_models/list_parts_keeper.dart';
import 'package:flutter/foundation.dart';

export 'package:anix/ui/core/utils/list_filtering.dart';

class MyListViewModel extends ChangeNotifier
    with SafeChangeNotifier, ListFiltering, ListEdits, FinishedTitles {
  MyListViewModel({
    required this._mediaRepository,
    required this._authViewModel,
    this._preferences,
  }) {
    selectedStatus = MediaListStatus.current;
    unawaited(_restorePreferences());
    unawaited(restoreKept());
  }

  final MediaRepository _mediaRepository;
  final AuthViewModel _authViewModel;

  @override
  MediaRepository get mediaRepository => _mediaRepository;

  @override
  ListPreferencesRepository? get listPreferences => _preferences;

  @override
  bool get canEdit => _authViewModel.session.isAuthenticated;

  /// Remembers the layout and each list's default order between launches;
  /// null keeps them in memory only. An order picked on screen belongs to
  /// that list: another list opens in its own default.
  final ListPreferencesRepository? _preferences;
  bool _viewModeChosen = false;

  Future<void> _restorePreferences() async {
    final preferences = _preferences;
    if (preferences == null) return;
    final mode = await preferences.loadViewMode();
    final sorts = await preferences.loadDefaultSorts();
    // Choices made while this was loading win.
    _defaultSorts = {...sorts, ..._defaultSorts};
    if (!_sortChosen) _resetSort();
    // A choice made while this was loading wins.
    if (mode != null && !_viewModeChosen) viewMode = mode;
    notifyListeners();
  }

  MediaType _selectedType = MediaType.anime;
  MediaType get selectedType => _selectedType;

  /// The orders the list on screen offers.
  List<ListSortOption> get sortOptions => ListSorts.optionsFor(
    _customList != null ? null : selectedStatus,
    type: _selectedType,
  );

  /// Defaults the user picked in settings, per list.
  Map<MediaListStatus?, ListSortOption> _defaultSorts = {};

  /// Whether the order on screen was picked by hand (it then stays when the
  /// saved defaults arrive).
  bool _sortChosen = false;

  /// Whether any list opens in an order the user picked over the app's.
  bool get hasCustomDefaultSorts => ListSorts.configurable.any(
    (status) => defaultSortFor(status) != ListSorts.defaultFor(status),
  );

  /// The order [status]'s list (null: All) opens in.
  ListSortOption defaultSortFor(MediaListStatus? status) =>
      ListSorts.defaultFor(status, chosen: _defaultSorts);

  /// Makes [option] the order [status]'s list opens in, and applies it now
  /// when that list is on screen in its default order.
  void setDefaultSort(MediaListStatus? status, ListSortOption option) {
    if (defaultSortFor(status) == option) return;
    final shownStatus = selectedStatus == MediaListStatus.repeating
        ? MediaListStatus.current
        : selectedStatus;
    final showsDefault =
        _customList == null &&
        shownStatus == status &&
        sortOption == defaultSortFor(status);
    _defaultSorts = {..._defaultSorts, status: option};
    unawaited(_preferences?.saveDefaultSorts(_defaultSorts));
    if (showsDefault) _resetSort();
    notifyListeners();
  }

  /// One of the user's own AniList lists, shown in place of a status.
  String? _customList;
  String? get customList => _customList;

  final Set<MediaType> _loadedTypes = {};

  int _listRequestId = 0;
  bool _isLoadingBoth = false;
  bool get hasLoaded => _loadedTypes.isNotEmpty;

  bool hasLoadedType(MediaType type) => _loadedTypes.contains(type);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Object? _error;
  Object? get error => _error;

  @override
  Object get listKey => (super.listKey, _customList);

  List<MediaListEntry>? _cachedRankedPlanned;
  Map<int, int>? _cachedRecommendedRank;
  Object? _rankedFrom;

  /// The ranks go over the whole list: they are kept while it is the same, for
  /// a minute at most, as an episode may air meanwhile.
  void _dropOldRanks() {
    final minute =
        DateTime.now().millisecondsSinceEpoch ~/ Duration.millisecondsPerMinute;
    final key = (listKey, sortOption, minute);
    if (key == _rankedFrom) return;
    _rankedFrom = key;
    _cachedRankedPlanned = null;
    _cachedRecommendedRank = null;
  }

  @override
  List<MediaListEntry> get allEntries => entriesFor(_selectedType);

  /// The user's own lists with how many titles each holds.
  Map<String, int> get customListCounts =>
      MediaListQuery.customListCounts(allEntries);

  @override
  List<MediaListEntry> selectStatusEntries() => _customList == null
      ? super.selectStatusEntries()
      : [
          for (final entry in allEntries)
            if (entry.customLists.contains(_customList)) entry,
        ];

  @override
  Future<Map<int, Set<String>>> readListTags() => _mediaRepository.getListTags(
    userName: _authViewModel.session.username,
    type: selectedType,
  );

  @override
  bool Function(MediaListEntry entry)? get sinks =>
      selectedStatus == null || _customList != null
      ? null
      : (entry) => entry.isWaiting;

  /// The best planned title to start today, if any can be started.
  MediaListEntry? get bestPlanned {
    _dropOldRanks();
    return (_cachedRankedPlanned ??= PlannedSuggestions.rank(
      allEntries,
      now: DateTime.now(),
    )).firstOrNull;
  }

  /// Whether All is split in a part for each status.
  bool get isInParts =>
      selectedStatus == null &&
      _customList == null &&
      sortOption == ListSortOption.recommended;

  /// All, part by part: in the lists one goes on from, the best pick first and
  /// what is still to come last; in the others, the best scored first.
  List<MediaListEntry> _rankParts() {
    final open = {
      for (final (i, entry) in PlannedSuggestions.rankOpen(
        allEntries,
        now: DateTime.now(),
      ).indexed)
        entry.id: i,
    };
    return [
      for (final status in ListPartsKeeper.order)
        ...MediaListQuery.sort(
          MediaListQuery.entriesForStatus(allEntries, status),
          by:
              status == MediaListStatus.completed ||
                  status == MediaListStatus.dropped
              ? ListSortOption.score
              : ListSortOption.recommended,
          ascending: false,
          sinks: (entry) => entry.isWaiting,
          recommendedRank: open,
        ),
    ];
  }

  /// Places in the recommended order: the same measure as the suggestions',
  /// without its daily turn, so the list holds still.
  @override
  Map<int, int> get recommendedRank {
    _dropOldRanks();
    return _cachedRecommendedRank ??= {
      for (final (i, entry) in _recommendedOrder().indexed) entry.id: i,
    };
  }

  List<MediaListEntry> _recommendedOrder() {
    if (isInParts) return _rankParts();
    final now = DateTime.now();
    return selectedStatus == MediaListStatus.planning && _customList == null
        ? PlannedSuggestions.rank(allEntries, now: now, daily: false)
        : PlannedSuggestions.rankOpen(allEntries, now: now);
  }

  /// Whether the completed titles are shown under the year of each.
  bool get isByYear =>
      _customList == null &&
      selectedStatus == MediaListStatus.completed &&
      sortOption == ListSortOption.completion;

  /// The finished titles to offer to complete now: only over the whole list
  /// being watched.
  List<MediaListEntry> get finishedToOffer =>
      selectedStatus == MediaListStatus.current &&
          _customList == null &&
          filterQuery.isEmpty &&
          !hasActiveFilters
      ? finishedIn(_selectedType)
      : const [];

  /// The title Planning opens with: today's pick, else the last one changed.
  MediaListEntry? get firstPlanned =>
      bestPlanned ?? MediaListQuery.latest(statusEntries);

  void setSelectedType(MediaType type) {
    if (_selectedType == type) return;
    _selectedType = type;
    _customList = null;
    resetFilters();
    if (!_sortChosen || !sortOptions.contains(sortOption)) _resetSort();
    notifyListeners();
    if (_isLoading && _isLoadingBoth) return;
    if (!hasLoadedType(type)) loadLists();
  }

  @override
  void setSelectedStatus(MediaListStatus? status) {
    if (selectedStatus == status && _customList == null) return;
    _showList(status: status);
  }

  /// Shows one of the user's own lists in place of a status.
  void selectCustomList(String name) {
    if (_customList == name) return;
    _showList(customList: name);
  }

  void _showList({MediaListStatus? status, String? customList}) {
    selectedStatus = status;
    _customList = customList;
    quickFilter = ListQuickFilter.all;
    _resetSort();
    notifyListeners();
  }

  /// Another list opens in its own default order: one picked for a list (by
  /// score, in Completed) would otherwise hide another's caught-up agenda.
  void _resetSort() {
    sortBy(
      _customList != null
          ? ListSorts.forCustomLists
          : ListSorts.defaultFor(
              selectedStatus,
              type: _selectedType,
              chosen: _defaultSorts,
            ),
    );
    _sortChosen = false;
  }

  @override
  void setSortOption(ListSortOption option) {
    _sortChosen = true;
    super.setSortOption(option);
  }

  @override
  void setViewMode(ListViewMode mode) {
    if (viewMode == mode) return;
    _viewModeChosen = true;
    super.setViewMode(mode);
    unawaited(_preferences?.saveViewMode(mode));
  }

  /// Shows the lists saved in an earlier launch until the fresh ones arrive.
  Future<void> _showSavedLists(String userName) => Future.wait([
    for (final type in MediaType.values) _showSavedList(userName, type),
  ]);

  Future<void> _showSavedList(String userName, MediaType type) async {
    final saved = await _mediaRepository.savedUserList(
      userName: userName,
      type: type,
    );
    if (saved == null ||
        saved.isEmpty ||
        hasLoadedType(type) ||
        entriesFor(type).isNotEmpty) {
      return;
    }
    showSaved(type, saved);
    notifyListeners();
  }

  @override
  Future<void> freshList(MediaType type) async {
    while (_isLoading && !hasLoadedType(type)) {
      await _loading;
    }
    // A load of the other type only may have taken the place of its own.
    if (!hasLoadedType(type) && _error == null) await loadLists(both: true);
    if (!hasLoadedType(type)) {
      Error.throwWithStackTrace(
        _error ?? const AniListException(AniListErrorCode.requestFailed),
        StackTrace.current,
      );
    }
  }

  /// [media]'s entry; null only once its list is known not to have it, for what
  /// adds it not to write over the progress it has. One from an earlier launch
  /// does, unless it has to be [fresh]. Fails when the list can't be loaded.
  Future<MediaListEntry?> entryOnList(Media media, {bool fresh = false}) async {
    requireSignIn();
    final type = media.type;
    if (!hasLoadedType(type) && (fresh || findEntry(media.id) == null)) {
      // One that failed is asked for again.
      if (!_isLoading) await loadLists(both: true);
      await freshList(type);
    }
    return findEntry(media.id);
  }

  /// Puts [media] on Planning; null when it was on a list already.
  Future<MediaListEntry?> plan(Media media) async =>
      await entryOnList(media) == null
      ? await saveEntry(
          mediaId: media.id,
          status: MediaListStatus.planning,
          progress: 0,
        )
      : null;

  Future<void>? _loading;

  Future<void> loadLists({bool both = false, bool forceRefresh = false}) {
    final load = _loadLists(both: both, forceRefresh: forceRefresh);
    _loading = load;
    return load;
  }

  Future<void> _loadLists({
    required bool both,
    required bool forceRefresh,
  }) async {
    final session = _authViewModel.session;
    if (!session.hasUser) return;

    final requestId = ++_listRequestId;
    final types = both ? MediaType.values : [_selectedType];
    final epochSnapshot = startFetch();
    _isLoading = true;
    _isLoadingBoth = both;
    _error = null;
    notifyListeners();
    if (!hasLoaded) unawaited(_showSavedLists(session.username));

    try {
      final lists = await Future.wait([
        for (final type in types)
          _mediaRepository.getUserList(
            userName: session.username,
            type: type,
            forceRefresh: forceRefresh,
          ),
      ]);
      if (requestId != _listRequestId) return;
      for (final (i, type) in types.indexed) {
        showFetched(type, lists[i], epochSnapshot);
        _loadedTypes.add(type);
      }
    } catch (e) {
      if (requestId != _listRequestId) return;
      _error = e;
    } finally {
      if (requestId == _listRequestId) {
        _isLoading = false;
        _isLoadingBoth = false;
        notifyListeners();
      }
    }
  }
}
