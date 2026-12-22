import 'package:anix/data/services/auth_storage_service.dart';

/// The user's recent Explore searches, kept on the device (newest first,
/// without case-insensitive duplicates, at most [maxEntries]).
class SearchHistoryRepository {
  SearchHistoryRepository({required this._storage});

  final AuthStorageService _storage;

  static const int maxEntries = 8;

  Future<List<String>> load() => _storage.getRecentSearches();

  /// Puts [query] first and returns the new list; blank queries are ignored.
  Future<List<String>> add(String query) async {
    final text = query.trim();
    final current = await load();
    if (text.isEmpty) return current;
    final key = text.toLowerCase();
    final next = [
      text,
      ...current.where((q) => q.toLowerCase() != key),
    ].take(maxEntries).toList();
    await _storage.saveRecentSearches(next);
    return next;
  }

  /// Removes [query] and returns the new list.
  Future<List<String>> remove(String query) async {
    final key = query.trim().toLowerCase();
    final next = [
      for (final q in await load())
        if (q.toLowerCase() != key) q,
    ];
    await _storage.saveRecentSearches(next);
    return next;
  }

  Future<void> clear() => _storage.saveRecentSearches(const []);
}
