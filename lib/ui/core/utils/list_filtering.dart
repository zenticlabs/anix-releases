import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:flutter/foundation.dart';

export 'package:anix/domain/utils/media_list_query.dart';

/// Narrowing a list by status, filters and search, and ordering it: what My
/// List and the lists of other people's profiles have in common. What it
/// derives is kept until the next [notifyListeners].
mixin ListFiltering on ChangeNotifier {
  /// Every entry of the type on screen (anime or manga).
  List<MediaListEntry> get allEntries;

  MediaListStatus? _selectedStatus;

  /// The status shown; null is all of them together.
  MediaListStatus? get selectedStatus => _selectedStatus;
  @protected
  set selectedStatus(MediaListStatus? value) => _selectedStatus = value;

  ListQuickFilter _quickFilter = ListQuickFilter.all;
  ListQuickFilter get quickFilter => _quickFilter;
  @protected
  set quickFilter(ListQuickFilter value) => _quickFilter = value;

  String? _formatFilter;
  String? get formatFilter => _formatFilter;

  Set<String> _genreFilters = const {};
  Set<String> get genreFilters => _genreFilters;

  Set<String> _excludedGenres = const {};

  /// Genres a title must not have.
  Set<String> get excludedGenres => _excludedGenres;

  String _filterQuery = '';
  String get filterQuery => _filterQuery;

  ListSortOption _sortOption = ListSortOption.updated;
  ListSortOption get sortOption => _sortOption;

  bool _sortAscending = false;
  bool get sortAscending => _sortAscending;

  ListViewMode _viewMode = ListViewMode.list;
  ListViewMode get viewMode => _viewMode;
  @protected
  set viewMode(ListViewMode value) => _viewMode = value;

  List<MediaListEntry>? _statusEntries;
  List<MediaListEntry>? _filteredEntries;
  List<String>? _availableFormats;
  final Map<MediaListStatus?, int> _statusCounts = {};

  @override
  void notifyListeners() {
    _statusEntries = null;
    _filteredEntries = null;
    _availableFormats = null;
    _statusCounts.clear();
    super.notifyListeners();
  }

  /// The entries of the list on screen, before the filters.
  List<MediaListEntry> get statusEntries =>
      _statusEntries ??= selectStatusEntries();

  @protected
  List<MediaListEntry> selectStatusEntries() =>
      MediaListQuery.entriesForStatus(allEntries, _selectedStatus);

  /// Which entries go last, see [MediaListQuery.filterAndSort].
  @protected
  bool Function(MediaListEntry entry)? get sinks =>
      _selectedStatus == null ? null : (entry) => entry.isWaiting;

  /// The place of each entry id in the recommended order.
  @protected
  Map<int, int> get recommendedRank => const {};

  List<MediaListEntry> get filteredEntries =>
      _filteredEntries ??= MediaListQuery.filterAndSort(
        statusEntries,
        quickFilter: _quickFilter,
        formatFilter: _formatFilter,
        genreFilters: _genreFilters,
        excludedGenres: _excludedGenres,
        searchQuery: _filterQuery,
        sortOption: _sortOption,
        sortAscending: _sortAscending,
        sinks: sinks,
        recommendedRank: _sortOption == ListSortOption.recommended
            ? recommendedRank
            : const {},
      );

  bool get hasActiveFilters =>
      _quickFilter != ListQuickFilter.all ||
      _formatFilter != null ||
      _genreFilters.isNotEmpty ||
      _excludedGenres.isNotEmpty;

  List<String> get availableFormats =>
      _availableFormats ??= MediaListQuery.availableFormats(allEntries);

  /// Genres of the list being shown, with how many of its titles have each.
  Map<String, int> get genreCounts => MediaListQuery.genreCounts(statusEntries);

  int get newEpisodesCountInStatus =>
      statusEntries.where(MediaListQuery.hasNewEpisode).length;

  int countForStatus(MediaListStatus? status) => _statusCounts[status] ??=
      MediaListQuery.countForStatus(allEntries, status);

  /// How many titles these filters would leave.
  int previewFilterCount({
    required ListQuickFilter quickFilter,
    required String? formatFilter,
    required Set<String> genreFilters,
    Set<String> excludedGenres = const {},
  }) => statusEntries
      .where(
        (entry) => MediaListQuery.matchesFilters(
          entry,
          quickFilter: quickFilter,
          formatFilter: formatFilter,
          genreFilters: genreFilters,
          excludedGenres: excludedGenres,
          searchQuery: _filterQuery,
        ),
      )
      .length;

  void setSelectedStatus(MediaListStatus? status) {
    if (_selectedStatus == status) return;
    _selectedStatus = status;
    _quickFilter = ListQuickFilter.all;
    notifyListeners();
  }

  /// Orders the list by [option]; the one already in use changes direction.
  void setSortOption(ListSortOption option) {
    if (_sortOption == option) {
      _sortAscending = !_sortAscending;
    } else {
      sortBy(option);
    }
    notifyListeners();
  }

  @protected
  void sortBy(ListSortOption option) {
    _sortOption = option;
    _sortAscending = ListSorts.startsAscending(option);
  }

  void setQuickFilter(ListQuickFilter filter) {
    if (_quickFilter == filter) return;
    _quickFilter = filter;
    notifyListeners();
  }

  void applyFilters({
    required ListQuickFilter quickFilter,
    String? formatFilter,
    Set<String> genreFilters = const {},
    Set<String> excludedGenres = const {},
    ListSortOption? sortOption,
    bool? sortAscending,
  }) {
    _quickFilter = quickFilter;
    _formatFilter = formatFilter;
    _genreFilters = Set.unmodifiable(genreFilters);
    _excludedGenres = Set.unmodifiable(excludedGenres);
    _sortOption = sortOption ?? _sortOption;
    _sortAscending = sortAscending ?? _sortAscending;
    notifyListeners();
  }

  void clearFormatFilter() {
    if (_formatFilter == null) return;
    _formatFilter = null;
    notifyListeners();
  }

  void removeGenreFilter(String genre) {
    if (!_genreFilters.contains(genre)) return;
    _genreFilters = Set.unmodifiable({..._genreFilters}..remove(genre));
    notifyListeners();
  }

  void removeExcludedGenre(String genre) {
    if (!_excludedGenres.contains(genre)) return;
    _excludedGenres = Set.unmodifiable({..._excludedGenres}..remove(genre));
    notifyListeners();
  }

  void clearFilters() {
    resetFilters();
    notifyListeners();
  }

  @protected
  void resetFilters() {
    _quickFilter = ListQuickFilter.all;
    _formatFilter = null;
    _genreFilters = const {};
    _excludedGenres = const {};
  }

  void setFilterQuery(String query) {
    _filterQuery = query;
    notifyListeners();
  }

  void setViewMode(ListViewMode mode) {
    if (_viewMode == mode) return;
    _viewMode = mode;
    notifyListeners();
  }
}
