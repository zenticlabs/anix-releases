import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';

/// How the user likes to see My List (layout) and what it already taught
/// them, kept on the device.
class ListPreferencesRepository {
  ListPreferencesRepository({required this._storage});

  final AuthStorageService _storage;

  /// The saved layout, or null when none was chosen yet. The names of older
  /// versions still count; the compact grid is gone, so it opens as the grid.
  Future<ListViewMode?> loadViewMode() async {
    final saved = await _storage.getListViewMode();
    return ListViewMode.values.asNameMap()[switch (saved) {
      'listCompact' => 'compact',
      'gridCompact' => 'grid',
      _ => saved,
    }];
  }

  Future<void> saveViewMode(ListViewMode mode) =>
      _storage.saveListViewMode(mode.name);

  /// The order each list opens in, where the user chose one. Unknown or
  /// retired orders are left out (the list's own default applies).
  /// Each list's chosen order; the null key is All.
  Future<Map<MediaListStatus?, ListSortOption>> loadDefaultSorts() async {
    final statuses = <String, MediaListStatus?>{
      ...MediaListStatus.values.asNameMap(),
      _allKey: null,
    };
    final orders = ListSortOption.values.asNameMap();
    return {
      for (final pair in await _storage.getListDefaultSorts())
        if (pair.split(':') case [
          final s,
          final o,
        ] when statuses.containsKey(s) && orders[o] != null)
          statuses[s]: orders[o]!,
    };
  }

  Future<void> saveDefaultSorts(Map<MediaListStatus?, ListSortOption> sorts) =>
      _storage.saveListDefaultSorts([
        for (final MapEntry(:key, :value) in sorts.entries)
          '${key?.name ?? _allKey}:${value.name}',
      ]);

  static const _allKey = 'all';

  /// Titles whose series' page was already opened on this device.
  Future<Set<int>> loadOpenedSeries() async => {
    for (final id in await _storage.getOpenedSeries()) ?int.tryParse(id),
  };

  Future<void> saveOpenedSeries(Set<int> mediaIds) =>
      _storage.saveOpenedSeries([for (final id in mediaIds) '$id']);

  /// List entries with every episode marked that the user chose to leave in
  /// Watching.
  Future<Set<int>> loadKeptWatching() async => {
    for (final id in await _storage.getKeptWatching()) ?int.tryParse(id),
  };

  Future<void> saveKeptWatching(Set<int> entryIds) =>
      _storage.saveKeptWatching([for (final id in entryIds) '$id']);

  /// What the messages over the list already said (`ListMomentMemory`).
  Future<List<String>> loadListMoments() => _storage.getListMoments();

  Future<void> saveListMoments(List<String> pairs) =>
      _storage.saveListMoments(pairs);
}
