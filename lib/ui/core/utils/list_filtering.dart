import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/domain/utils/tag_filter.dart';
import 'package:flutter/foundation.dart';

export 'package:anix/domain/utils/media_list_query.dart';

/// Narrowing a list by status, filters and search, and ordering it: what My
/// List and the lists of other people's profiles have in common. What it
/// derives from the titles is kept while they and the list on screen are the
/// same ([listKey]); what the filters leave, until the next [notifyListeners].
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

  TagFilter _tagFilter = TagFilter.none;
  TagFilter get tagFilter => _tagFilter;

  /// The tags of the titles by media id, once [loadTagCounts] asked for them.
  Map<int, Set<String>> _tagsByMedia = const {};

  /// Reads the tags of the titles in the list on screen.
  @protected
  Future<Map<int, Set<String>>> readListTags();

  /// Tags of the list being shown, with how many of its titles have each.
  /// They aren't part of the list: AniList is asked when the filters open.
  Future<Map<String, int>> loadTagCounts() async {
    _tagsByMedia = {..._tagsByMedia, ...await readListTags()};
    return MediaListQuery.tagCounts(statusEntries, _tagsByMedia);
  }

  List<MediaListEntry> _withTags(TagFilter filter) => filter.isActive
      ? [
          for (final entry in statusEntries)
            if (filter.matches(_tagsByMedia[entry.mediaId] ?? const {})) entry,
        ]
      : statusEntries;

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
  List<MediaListEntry>? _matchingEntries;
  List<MediaListEntry>? _filteredEntries;
  List<String>? _availableFormats;
  final Map<MediaListStatus?, int> _statusCounts = {};

  /// Tells one list on screen from another. The titles go by identity: an edit
  /// makes a new list, typing a search doesn't.
  @protected
  Object get listKey => (allEntries, _selectedStatus);

  Object? _derivedFrom;

  void _dropOutdated() {
    final key = listKey;
    if (key == _derivedFrom) return;
    _derivedFrom = key;
    _statusEntries = null;
    _availableFormats = null;
    _statusCounts.clear();
  }

  @override
  void notifyListeners() {
    _matchingEntries = null;
    _filteredEntries = null;
    super.notifyListeners();
  }

  /// The entries of the list on screen, before the filters.
  List<MediaListEntry> get statusEntries {
    _dropOutdated();
    return _statusEntries ??= selectStatusEntries();
  }

  @protected
  List<MediaListEntry> selectStatusEntries() =>
      MediaListQuery.entriesForStatus(allEntries, _selectedStatus);

  /// Which entries go last, see [MediaListQuery.sort].
  @protected
  bool Function(MediaListEntry entry)? get sinks =>
      _selectedStatus == null ? null : (entry) => entry.isWaiting;

  /// The place of each entry id in the recommended order.
  @protected
  Map<int, int> get recommendedRank => const {};

  /// What the filters leave, in no order: enough to count them, and the order
  /// costs more than all the rest.
  List<MediaListEntry> get matchingEntries => _matchingEntries ??= [
    for (final entry in _withTags(_tagFilter))
      if (MediaListQuery.matchesFilters(
        entry,
        quickFilter: _quickFilter,
        formatFilter: _formatFilter,
        genreFilters: _genreFilters,
        excludedGenres: _excludedGenres,
        searchQuery: _filterQuery,
      ))
        entry,
  ];

  List<MediaListEntry> get filteredEntries =>
      _filteredEntries ??= MediaListQuery.sort(
        matchingEntries,
        by: _sortOption,
        ascending: _sortAscending,
        sinks: sinks,
        recommendedRank: _sortOption == ListSortOption.recommended
            ? recommendedRank
            : const {},
      );

  bool get hasActiveFilters =>
      _quickFilter != ListQuickFilter.all ||
      _formatFilter != null ||
      _genreFilters.isNotEmpty ||
      _excludedGenres.isNotEmpty ||
      _tagFilter.isActive;

  /// Tells the filters in use from any others.
  Object get filterKey {
    String all(Set<String> picks) => (picks.toList()..sort()).join('\n');
    return (
      _quickFilter,
      _formatFilter,
      (all(_genreFilters), all(_excludedGenres)),
      (all(_tagFilter.included), all(_tagFilter.excluded)),
    );
  }

  List<String> get availableFormats {
    _dropOutdated();
    return _availableFormats ??= MediaListQuery.availableFormats(allEntries);
  }

  /// Genres of the list being shown, with how many of its titles have each.
  Map<String, int> get genreCounts => MediaListQuery.genreCounts(statusEntries);

  int countForStatus(MediaListStatus? status) {
    _dropOutdated();
    return _statusCounts[status] ??= MediaListQuery.countForStatus(
      allEntries,
      status,
    );
  }

  /// How many titles these filters would leave.
  int previewFilterCount({
    required ListQuickFilter quickFilter,
    required String? formatFilter,
    required Set<String> genreFilters,
    Set<String> excludedGenres = const {},
    TagFilter tags = TagFilter.none,
  }) => _withTags(tags)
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
    TagFilter tags = TagFilter.none,
  }) {
    _quickFilter = quickFilter;
    _formatFilter = formatFilter;
    _genreFilters = Set.unmodifiable(genreFilters);
    _excludedGenres = Set.unmodifiable(excludedGenres);
    _tagFilter = tags;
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

  void removeTag(String tag) {
    _tagFilter = _tagFilter.without(tag);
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
    _tagFilter = TagFilter.none;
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
