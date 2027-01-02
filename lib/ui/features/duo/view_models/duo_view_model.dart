import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/attribute_filter.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/foundation.dart';

enum DuoSharedFilter { all, bothWatching, bothCompleted }

enum DuoSharedSort { agreement, disagreement, myScore, friendScore, title }

enum DuoExclusiveFilter { all, completed, highScore, current }

enum DuoExclusiveSort { score, communityScore, updated, title }

class DuoViewModel extends ChangeNotifier with SafeChangeNotifier {
  DuoViewModel({
    required this._userRepository,
    required this._mediaRepository,
    required this._authViewModel,
    required this._targetUsername,
  });

  final UserRepository _userRepository;
  final MediaRepository _mediaRepository;
  final AuthViewModel _authViewModel;

  String _targetUsername;
  String get targetUsername => _targetUsername;

  MediaType _selectedType = MediaType.anime;
  MediaType get selectedType => _selectedType;

  final Map<MediaType, DuoComparison> _comparisons = {};
  final Map<MediaType, Object> _errors = {};
  MediaType? _loadingType;
  int _requestId = 0;

  DuoSharedFilter _sharedFilter = DuoSharedFilter.all;
  DuoSharedFilter get sharedFilter => _sharedFilter;

  DuoSharedSort _sharedSort = DuoSharedSort.agreement;
  DuoSharedSort get sharedSort => _sharedSort;

  bool _sharedSortAscending = false;
  bool get sharedSortAscending => _sharedSortAscending;

  String _sharedQuery = '';

  AttributeFilter _sharedAttributes = AttributeFilter.none;
  AttributeFilter get sharedAttributes => _sharedAttributes;

  DuoExclusiveFilter _exclusiveFilter = DuoExclusiveFilter.all;
  DuoExclusiveFilter get exclusiveFilter => _exclusiveFilter;

  DuoExclusiveSort _exclusiveSort = DuoExclusiveSort.score;
  DuoExclusiveSort get exclusiveSort => _exclusiveSort;

  bool _exclusiveSortAscending = false;
  bool get exclusiveSortAscending => _exclusiveSortAscending;

  String _exclusiveQuery = '';

  AttributeFilter _exclusiveAttributes = AttributeFilter.none;
  AttributeFilter get exclusiveAttributes => _exclusiveAttributes;

  DuoComparison? get currentComparison => _comparisons[_selectedType];

  Iterable<Media> get _sharedMedia =>
      currentComparison?.shared.map((item) => item.media) ?? const [];

  List<MediaListEntry> get _exclusiveEntries =>
      currentComparison?.onlyFriend ?? const [];

  List<String> get availableSharedFormats =>
      MediaListQuery.availableFormatsFromMedia(_sharedMedia);

  /// Genres of the titles both have, with how many have each.
  Map<String, int> get sharedGenreCounts =>
      MediaListQuery.genreCountsFromMedia(_sharedMedia);

  List<String> get availableExclusiveFormats =>
      MediaListQuery.availableFormats(_exclusiveEntries);

  Map<String, int> get exclusiveGenreCounts =>
      MediaListQuery.genreCounts(_exclusiveEntries);

  /// The tags of the friend's titles by media id: their list has every title
  /// both tabs show.
  Map<int, Set<String>> _tagsByMedia = const {};

  Set<String> _tagsOf(Media media) => _tagsByMedia[media.id] ?? const {};

  Future<void> _loadTags() async {
    final tags = await _mediaRepository.getListTags(
      userName: _targetUsername,
      type: _selectedType,
    );
    _tagsByMedia = {..._tagsByMedia, ...tags};
    _filteredShared = null;
    _filteredExclusive = null;
  }

  /// Tags of the titles both have, with how many have each.
  Future<Map<String, int>> loadSharedTagCounts() async {
    await _loadTags();
    return MediaListQuery.tagCounts(
      currentComparison?.shared.map((item) => item.friendEntry) ?? const [],
      _tagsByMedia,
    );
  }

  Future<Map<String, int>> loadExclusiveTagCounts() async {
    await _loadTags();
    return MediaListQuery.tagCounts(_exclusiveEntries, _tagsByMedia);
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Object? get error => _errors[_selectedType];

  // What the filters leave, kept until the next [notifyListeners].
  List<DuoSharedItem>? _filteredShared;
  List<MediaListEntry>? _filteredExclusive;

  @override
  void notifyListeners() {
    _filteredShared = null;
    _filteredExclusive = null;
    super.notifyListeners();
  }

  List<DuoSharedItem> get filteredShared => _filteredShared ??= _filterShared();

  List<MediaListEntry> get filteredExclusive =>
      _filteredExclusive ??= _filterExclusive();

  List<DuoSharedItem> _filterShared() {
    final comp = currentComparison;
    if (comp == null) return const [];

    final myFormat = comp.me.scoreFormat;
    final friendFormat = comp.friend.scoreFormat;
    final q = _sharedQuery.trim().toLowerCase();

    final list = comp.shared.where((item) {
      switch (_sharedFilter) {
        case DuoSharedFilter.all:
          break;
        case DuoSharedFilter.bothWatching:
          if (!item.bothWatching) return false;
        case DuoSharedFilter.bothCompleted:
          if (!item.bothCompleted) return false;
      }
      return _sharedAttributes.matches(
            item.media,
            mediaTags: _tagsOf(item.media),
          ) &&
          item.media.title.matches(q);
    }).toList();

    int compareDesc(DuoSharedItem a, DuoSharedItem b) {
      switch (_sharedSort) {
        case DuoSharedSort.agreement:
          if (a.bothScored != b.bothScored) return a.bothScored ? -1 : 1;
          if (!a.bothScored) {
            return b.myEntry.updatedAt.compareTo(a.myEntry.updatedAt);
          }
          final diffCmp = a
              .normalizedScoreDifference(myFormat, friendFormat)
              .compareTo(b.normalizedScoreDifference(myFormat, friendFormat));
          if (diffCmp != 0) return diffCmp;
          final sumA =
              DuoComparison.normalizeScore(a.myEntry.score, myFormat) +
              DuoComparison.normalizeScore(a.friendEntry.score, friendFormat);
          final sumB =
              DuoComparison.normalizeScore(b.myEntry.score, myFormat) +
              DuoComparison.normalizeScore(b.friendEntry.score, friendFormat);
          return sumB.compareTo(sumA);
        case DuoSharedSort.disagreement:
          if (a.bothScored != b.bothScored) return a.bothScored ? -1 : 1;
          if (!a.bothScored) {
            return b.myEntry.updatedAt.compareTo(a.myEntry.updatedAt);
          }
          return b
              .normalizedScoreDifference(myFormat, friendFormat)
              .compareTo(a.normalizedScoreDifference(myFormat, friendFormat));
        case DuoSharedSort.myScore:
          return b.myEntry.score.compareTo(a.myEntry.score);
        case DuoSharedSort.friendScore:
          return b.friendEntry.score.compareTo(a.friendEntry.score);
        case DuoSharedSort.title:
          return a.media.title.userPreferred.toLowerCase().compareTo(
            b.media.title.userPreferred.toLowerCase(),
          );
      }
    }

    list.sort((a, b) {
      final raw = compareDesc(a, b);
      if (_sharedSort == DuoSharedSort.title) {
        return _sharedSortAscending ? raw : -raw;
      }
      return _sharedSortAscending ? -raw : raw;
    });
    return list;
  }

  List<MediaListEntry> _filterExclusive() {
    final comp = currentComparison;
    if (comp == null) return const [];

    final format = comp.friend.scoreFormat;
    final q = _exclusiveQuery.trim().toLowerCase();

    final list = comp.onlyFriend.where((entry) {
      switch (_exclusiveFilter) {
        case DuoExclusiveFilter.all:
          break;
        case DuoExclusiveFilter.completed:
          if (entry.status != MediaListStatus.completed) return false;
        case DuoExclusiveFilter.highScore:
          if (DuoComparison.normalizeScore(entry.score, format) < 80) {
            return false;
          }
        case DuoExclusiveFilter.current:
          if (entry.status != MediaListStatus.current &&
              entry.status != MediaListStatus.repeating) {
            return false;
          }
      }
      return _exclusiveAttributes.matches(
            entry.media,
            mediaTags: _tagsOf(entry.media),
          ) &&
          entry.media.title.matches(q);
    }).toList();

    int compareDesc(MediaListEntry a, MediaListEntry b) {
      switch (_exclusiveSort) {
        case DuoExclusiveSort.score:
          return b.score.compareTo(a.score);
        case DuoExclusiveSort.communityScore:
          return (b.media.averageScore ?? -1).compareTo(
            a.media.averageScore ?? -1,
          );
        case DuoExclusiveSort.updated:
          return b.updatedAt.compareTo(a.updatedAt);
        case DuoExclusiveSort.title:
          return a.media.title.userPreferred.toLowerCase().compareTo(
            b.media.title.userPreferred.toLowerCase(),
          );
      }
    }

    list.sort((a, b) {
      final raw = compareDesc(a, b);
      if (_exclusiveSort == DuoExclusiveSort.title) {
        return _exclusiveSortAscending ? raw : -raw;
      }
      return _exclusiveSortAscending ? -raw : raw;
    });
    return list;
  }

  void setSharedFilter(DuoSharedFilter filter) {
    if (_sharedFilter == filter) return;
    _sharedFilter = filter;
    notifyListeners();
  }

  void setSharedSort(DuoSharedSort sort) {
    if (_sharedSort == sort) {
      _sharedSortAscending = !_sharedSortAscending;
    } else {
      _sharedSort = sort;
      _sharedSortAscending = sort == DuoSharedSort.title;
    }
    notifyListeners();
  }

  void setSharedQuery(String query) {
    _sharedQuery = query;
    notifyListeners();
  }

  void setSharedAttributes(AttributeFilter filter) {
    _sharedAttributes = filter;
    notifyListeners();
  }

  void setExclusiveFilter(DuoExclusiveFilter filter) {
    if (_exclusiveFilter == filter) return;
    _exclusiveFilter = filter;
    notifyListeners();
  }

  void setExclusiveSort(DuoExclusiveSort sort) {
    if (_exclusiveSort == sort) {
      _exclusiveSortAscending = !_exclusiveSortAscending;
    } else {
      _exclusiveSort = sort;
      _exclusiveSortAscending = sort == DuoExclusiveSort.title;
    }
    notifyListeners();
  }

  void setExclusiveQuery(String query) {
    _exclusiveQuery = query;
    notifyListeners();
  }

  void setExclusiveAttributes(AttributeFilter filter) {
    _exclusiveAttributes = filter;
    notifyListeners();
  }

  void setSelectedType(MediaType type) {
    if (_selectedType == type) return;
    _selectedType = type;
    _sharedAttributes = AttributeFilter.none;
    _exclusiveAttributes = AttributeFilter.none;
    notifyListeners();
    if (currentComparison == null && _targetUsername.isNotEmpty) {
      loadComparison();
    }
  }

  void setTargetUsername(String username) {
    if (username.isEmpty || username == _targetUsername) return;
    _targetUsername = username;
    _sharedQuery = '';
    _exclusiveQuery = '';
    _sharedFilter = DuoSharedFilter.all;
    _sharedAttributes = AttributeFilter.none;
    _exclusiveAttributes = AttributeFilter.none;
    clear();
    loadComparison();
  }

  /// [force] asks AniList again even for what is still fresh.
  Future<void> loadComparison({bool force = false}) async {
    final session = _authViewModel.session;
    if (!session.hasUser || _targetUsername.isEmpty) return;
    final targetType = _selectedType;
    if (!force &&
        (currentComparison != null ||
            (_isLoading && _loadingType == targetType))) {
      return;
    }

    final requestId = ++_requestId;
    _loadingType = targetType;
    _isLoading = true;
    _errors.remove(targetType);
    notifyListeners();

    try {
      final comparison = await _userRepository.loadDuoComparison(
        myUsername: session.username,
        friendUsername: _targetUsername,
        mediaType: targetType,
        forceRefresh: force,
      );
      if (requestId != _requestId) return;
      _comparisons[targetType] = comparison;
    } catch (e) {
      if (requestId != _requestId) return;
      _errors[targetType] = e;
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        _loadingType = null;
        notifyListeners();
      }
    }
  }

  void clear() {
    _requestId++;
    _comparisons.clear();
    _errors.clear();
    _isLoading = false;
    _loadingType = null;
    notifyListeners();
  }
}
