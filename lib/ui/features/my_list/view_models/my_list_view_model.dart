import 'dart:async';

import 'package:anix/data/repositories/list_preferences_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/planned_suggestions.dart';
import 'package:anix/ui/core/utils/list_filtering.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/foundation.dart';

export 'package:anix/ui/core/utils/list_filtering.dart';

class MyListViewModel extends ChangeNotifier
    with SafeChangeNotifier, ListFiltering {
  MyListViewModel({
    required this._mediaRepository,
    required this._authViewModel,
    this._preferences,
  }) {
    selectedStatus = MediaListStatus.current;
    unawaited(_restorePreferences());
  }

  final MediaRepository _mediaRepository;
  final AuthViewModel _authViewModel;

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
    _swipeLearned =
        _swipeLearned || await preferences.loadSuggestionSwipeLearned();
    _swipeRestored = true;
    // A choice made while this was loading wins.
    if (mode != null && !_viewModeChosen) viewMode = mode;
    notifyListeners();
  }

  bool _swipeLearned = false;
  bool _swipeRestored = false;

  /// Suri's suggestion card should show once that it can be thrown aside.
  /// Never before the saved answer is known, nor without one to keep.
  bool get showsSuggestionSwipeHint => _swipeRestored && !_swipeLearned;

  void learnSuggestionSwipe() {
    if (_swipeLearned) return;
    _swipeLearned = true;
    unawaited(_preferences?.saveSuggestionSwipeLearned());
    notifyListeners();
  }

  MediaType _selectedType = MediaType.anime;
  MediaType get selectedType => _selectedType;

  /// The orders the list on screen offers, its default first.
  List<ListSortOption> get sortOptions =>
      ListSorts.optionsFor(_customList != null ? null : selectedStatus);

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
      ListSorts.defaultFor(status, _defaultSorts);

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

  final Map<MediaType, List<MediaListEntry>> _entries = {};
  final Set<MediaType> _loadedTypes = {};

  final Set<int> _heldMediaIds = <int>{};

  /// Keeps a title where it is after a +1 that catches up with it, so it
  /// doesn't drop to the end of the list while that can still be undone.
  void hold(int mediaId) => _heldMediaIds.add(mediaId);

  void release(int mediaId) {
    final wasHighlight = _keptHighlight?.mediaId == mediaId;
    if (wasHighlight) _keptHighlight = null;
    if (_heldMediaIds.remove(mediaId) || wasHighlight) notifyListeners();
  }

  ({int mediaId, MediaType type, MediaListStatus? status})? _keptHighlight;

  /// Also keeps a title that is about to be finished as this list's highlight
  /// until [release], though it moves to another list.
  void holdAsHighlight(int mediaId) {
    hold(mediaId);
    _keptHighlight = (
      mediaId: mediaId,
      type: _selectedType,
      status: selectedStatus,
    );
  }

  MediaListEntry? get _keptEntry => switch (_keptHighlight) {
    (:final mediaId, :final type, :final status)
        when type == _selectedType && status == selectedStatus =>
      findEntry(mediaId),
    _ => null,
  };

  /// Nothing to watch or start yet; listed last in the automatic order.
  bool isToCome(MediaListEntry entry) =>
      entry.isWaiting && !_heldMediaIds.contains(entry.mediaId);

  /// Titles with a quick edit (a +1, a start) still being saved.
  final Set<int> _quickEdits = <int>{};
  final Map<int, Future<void>> _pendingMediaOps = <int, Future<void>>{};
  final Map<int, int> _localEditEpochs = <int, int>{};
  final Set<int> _deletedDuringLoad = <int>{};
  int _listRequestId = 0;
  bool _isLoadingBoth = false;
  bool get hasLoaded => _loadedTypes.isNotEmpty;

  bool hasLoadedType(MediaType type) => _loadedTypes.contains(type);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Object? _error;
  Object? get error => _error;

  ({MediaListEntry? entry})? _cachedPick;
  List<MediaListEntry>? _cachedRankedPlanned;
  Map<int, int>? _cachedRecommendedRank;

  @override
  void notifyListeners() {
    _cachedPick = null;
    _cachedRankedPlanned = null;
    _cachedRecommendedRank = null;
    super.notifyListeners();
  }

  @override
  List<MediaListEntry> get allEntries => entriesFor(_selectedType);

  List<MediaListEntry> entriesFor(MediaType type) => _entries[type] ?? const [];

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
      selectedStatus == null || _customList != null ? null : isToCome;

  /// The selected list's highlight, whatever is being searched in it.
  MediaListEntry? get _pick => (_cachedPick ??= (
    entry: _keptEntry ?? _highlightOf(selectedStatus),
  )).entry;

  /// The planned titles that can be started, best pick today first.
  List<MediaListEntry> get _rankedPlanned => _cachedRankedPlanned ??=
      PlannedSuggestions.rank(allEntries, now: DateTime.now());

  /// Places in the recommended order: the same ranking as the highlight's,
  /// without its daily turn, so the list holds still.
  @override
  Map<int, int> get recommendedRank => _cachedRecommendedRank ??= {
    for (final (i, entry) in PlannedSuggestions.rank(
      allEntries,
      now: DateTime.now(),
      daily: false,
    ).indexed)
      entry.id: i,
  };

  MediaListEntry? _highlightOf(MediaListStatus? status) =>
      status == MediaListStatus.planning
      ? _rankedPlanned.firstOrNull
      : MediaListQuery.highlight(
          MediaListQuery.filterAndSort(
            MediaListQuery.entriesForStatus(allEntries, status),
            quickFilter: ListQuickFilter.all,
            sortOption: sortOption,
            sortAscending: sortAscending,
            sinks: isToCome,
          ),
          status,
          day: DateTime.now().day,
          held: _heldMediaIds,
        );

  /// The entry shown large above the others; null in the grids, in a
  /// filtered list, in lists without one and while [highlightSuggestions]
  /// take its place.
  MediaListEntry? get highlight =>
      highlightSuggestions.isEmpty ? _listHighlight : null;

  MediaListEntry? get _listHighlight {
    return viewMode == ListViewMode.list &&
            _customList == null &&
            filterQuery.isEmpty &&
            !hasActiveFilters
        ? _pick
        : null;
  }

  /// Planned titles shown in the highlight's place, one at a time, when
  /// nothing being watched can be continued: the highlight would only say
  /// that everything is caught up.
  List<MediaListEntry> get highlightSuggestions {
    final pick = _listHighlight;
    if (pick == null ||
        selectedStatus != MediaListStatus.current ||
        pick.canStep ||
        _heldMediaIds.contains(pick.mediaId)) {
      return const [];
    }
    return plannedSuggestions;
  }

  /// How many planned titles can be started now.
  int get startablePlannedCount => _rankedPlanned.length;

  /// Whether what is still to come is shown apart, under its own title.
  bool get isSplit =>
      (highlight != null || highlightSuggestions.isNotEmpty) &&
      switch (selectedStatus) {
        MediaListStatus.current => sortOption == ListSortOption.updated,
        MediaListStatus.planning => sortOption == ListSortOption.recommended,
        _ => false,
      };

  /// The title whose art opens the tab: the highlight, else the last one
  /// changed in the list.
  Media? get coverStory =>
      (_pick ?? MediaListQuery.latest(statusEntries))?.media;

  /// Up to three planned titles of the selected type to suggest under a
  /// short list being watched, best first; empty in the other lists. Leaves
  /// out the one the planned list highlights (its best), unless it is the only
  /// one.
  List<MediaListEntry> get plannedSuggestions {
    if (selectedStatus != MediaListStatus.current) return const [];
    final ranked = _rankedPlanned;
    return ranked.length < 2 ? ranked : ranked.skip(1).take(3).toList();
  }

  MediaListEntry? findEntry(int mediaId) {
    for (final entries in _entries.values) {
      for (final e in entries) {
        if (e.mediaId == mediaId) return e;
      }
    }
    return null;
  }

  void setSelectedType(MediaType type) {
    if (_selectedType == type) return;
    _selectedType = type;
    _customList = null;
    resetFilters();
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
          ? ListSorts.defaultFor(null)
          : ListSorts.defaultFor(selectedStatus, _defaultSorts),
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
    unawaited(_preferences?.saveViewMode(mode));
    super.setViewMode(mode);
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
    _entries[type] = saved;
    notifyListeners();
  }

  /// [entry] as it is on AniList: one from a saved list may be days old, so
  /// an edit that builds on it waits for the fresh list, and fails with it.
  /// Null if it changed meanwhile: what was tapped is not what would be saved.
  Future<MediaListEntry?> _confirmed(MediaListEntry entry) async {
    final load = _loading;
    final type = entry.media.type;
    if (load == null ||
        hasLoadedType(type) ||
        findEntry(entry.mediaId) == null) {
      return entry;
    }
    await load;
    final error = _error;
    if (!hasLoadedType(type) && error != null) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    final fresh = findEntry(entry.mediaId);
    if (fresh == null ||
        (fresh.progress == entry.progress && fresh.status == entry.status)) {
      return entry;
    }
    return null;
  }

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
    final epochSnapshot = Map<int, int>.from(_localEditEpochs);
    _deletedDuringLoad.clear();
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
        _entries[type] = _mergeWithLocalEdits(
          lists[i],
          entriesFor(type),
          epochSnapshot,
        );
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

  List<MediaListEntry> _mergeWithLocalEdits(
    List<MediaListEntry> fetched,
    List<MediaListEntry> current,
    Map<int, int> epochSnapshot,
  ) {
    final currentByMediaId = <int, MediaListEntry>{
      for (final item in current) item.mediaId: item,
    };
    final result = <MediaListEntry>[];
    final seenIds = <int>{};

    for (final item in fetched) {
      seenIds.add(item.mediaId);
      final mutated =
          (_localEditEpochs[item.mediaId] ?? 0) !=
          (epochSnapshot[item.mediaId] ?? 0);
      if (!mutated) {
        result.add(item);
      } else if (!_deletedDuringLoad.contains(item.mediaId)) {
        final local = currentByMediaId[item.mediaId];
        if (local != null) result.add(local);
      }
    }

    for (final local in current) {
      if (seenIds.contains(local.mediaId)) continue;
      final mutated =
          (_localEditEpochs[local.mediaId] ?? 0) !=
          (epochSnapshot[local.mediaId] ?? 0);
      if (mutated && !_deletedDuringLoad.contains(local.mediaId)) {
        result.insert(0, local);
      }
    }
    return result;
  }

  Future<T> _serializeMediaOp<T>(int mediaId, Future<T> Function() op) {
    final prev = _pendingMediaOps[mediaId];
    final completer = Completer<void>();
    _pendingMediaOps[mediaId] = completer.future;
    return (() async {
      if (prev != null) {
        try {
          await prev;
        } catch (_) {}
      }
      try {
        return await op();
      } finally {
        if (identical(_pendingMediaOps[mediaId], completer.future)) {
          unawaited(_pendingMediaOps.remove(mediaId));
        }
        completer.complete();
      }
    })();
  }

  void _requireSignIn() {
    if (!_authViewModel.session.isAuthenticated) {
      throw const AniListException(AniListErrorCode.signInRequired);
    }
  }

  /// Marks one more episode or chapter, finishing the title with its last
  /// one. Returns the entry as it ends up.
  Future<MediaListEntry> incrementProgress(MediaListEntry entry) =>
      _quickEdit(entry, (current) {
        final total = current.media.totalUnits;
        if (total != null && current.progress >= total) return current;
        final progress = current.progress + 1;
        return current.copyWith(
          progress: progress,
          status: total != null && progress >= total
              ? MediaListStatus.completed
              : switch (current.status) {
                  MediaListStatus.planning ||
                  MediaListStatus.paused ||
                  MediaListStatus.dropped => MediaListStatus.current,
                  final status => status,
                },
        );
      });

  /// Moves a planning/paused/dropped entry to active watching/reading.
  Future<MediaListEntry> startEntry(MediaListEntry entry) => _quickEdit(
    entry,
    (current) => current.copyWith(status: MediaListStatus.current),
  );

  /// Shows [change] at once and saves it; AniList refusing it (the error is
  /// thrown) puts the entry back. Does nothing when [change] returns the
  /// entry it got or while the title's last quick edit is being saved.
  Future<MediaListEntry> _quickEdit(
    MediaListEntry entry,
    MediaListEntry Function(MediaListEntry current) change,
  ) async {
    _requireSignIn();
    if (identical(change(entry), entry)) return entry;
    if (!_quickEdits.add(entry.mediaId)) return entry;
    try {
      return await _serializeMediaOp(entry.mediaId, () async {
        final confirmed = await _confirmed(entry);
        final current = findEntry(entry.mediaId) ?? entry;
        if (confirmed == null) return current;
        final edited = change(current);
        if (identical(edited, current)) return current;
        _upsertLocal(
          edited.copyWith(
            updatedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          ),
        );
        try {
          final saved = await _mediaRepository.saveEntry(
            entryId: current.id,
            mediaId: current.mediaId,
            status: edited.status,
            progress: edited.progress,
          );
          _upsertLocal(saved);
          return saved;
        } catch (_) {
          _upsertLocal(current);
          rethrow;
        }
      });
    } finally {
      _quickEdits.remove(entry.mediaId);
    }
  }

  /// Restores a previously captured [MediaListEntry] snapshot (for undo).
  Future<MediaListEntry> restoreEntry(MediaListEntry previous) async {
    _requireSignIn();
    return _serializeMediaOp(previous.mediaId, () async {
      final current = findEntry(previous.mediaId);
      _upsertLocal(previous);

      try {
        final saved = await _mediaRepository.saveEntry(
          entryId: previous.id,
          mediaId: previous.mediaId,
          status: previous.status,
          progress: previous.progress,
          progressVolumes: previous.media.type == MediaType.manga
              ? previous.progressVolumes
              : null,
          score: previous.score,
          repeat: previous.repeat,
          notes: previous.notes,
          isPrivate: previous.isPrivate,
          // AniList fills these in when a title is started or finished.
          startedAt: previous.startedAt,
          completedAt: previous.completedAt,
        );
        _upsertLocal(saved);
        return saved;
      } catch (e) {
        if (current != null) _upsertLocal(current);
        rethrow;
      }
    });
  }

  Future<MediaListEntry> saveEntry({
    int? entryId,
    required int mediaId,
    required MediaListStatus status,
    required int progress,
    int? progressVolumes,
    double? score,
    int? repeat,
    String? notes,
    bool? isPrivate,
    List<double>? advancedScores,
    FuzzyDate? startedAt,
    FuzzyDate? completedAt,
  }) async {
    _requireSignIn();
    return _serializeMediaOp(mediaId, () async {
      final resolvedEntryId = entryId ?? findEntry(mediaId)?.id;
      final saved = await _mediaRepository.saveEntry(
        entryId: resolvedEntryId,
        mediaId: mediaId,
        status: status,
        progress: progress,
        progressVolumes: progressVolumes,
        score: score,
        repeat: repeat,
        notes: notes,
        isPrivate: isPrivate,
        advancedScores: advancedScores,
        startedAt: startedAt,
        completedAt: completedAt,
      );
      _upsertLocal(saved);
      return saved;
    });
  }

  Future<void> deleteEntry(MediaListEntry entry) async {
    _requireSignIn();
    return _serializeMediaOp(entry.mediaId, () async {
      await _mediaRepository.deleteEntry(entryId: entry.id);
      _localEditEpochs[entry.mediaId] =
          (_localEditEpochs[entry.mediaId] ?? 0) + 1;
      _deletedDuringLoad.add(entry.mediaId);
      final type = entry.media.type;
      _entries[type] = [
        for (final e in entriesFor(type))
          if (e.id != entry.id) e,
      ];
      notifyListeners();
    });
  }

  void _upsertLocal(MediaListEntry entry) {
    _localEditEpochs[entry.mediaId] =
        (_localEditEpochs[entry.mediaId] ?? 0) + 1;
    _deletedDuringLoad.remove(entry.mediaId);
    final type = entry.media.type;
    final list = entriesFor(type).toList();
    final idx = list.indexWhere((e) => e.mediaId == entry.mediaId);
    if (idx >= 0) {
      // A saved edit comes back without the user's own lists.
      list[idx] = entry.customLists.isEmpty
          ? entry.copyWith(customLists: list[idx].customLists)
          : entry;
    } else {
      list.insert(0, entry);
    }
    _entries[type] = list;
    notifyListeners();
  }
}
