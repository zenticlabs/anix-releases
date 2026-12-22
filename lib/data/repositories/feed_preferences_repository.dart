import 'package:anix/data/services/auth_storage_service.dart';

/// What the Feed keeps on the device between launches.
class FeedPreferencesRepository {
  FeedPreferencesRepository({required this._storage});

  final AuthStorageService _storage;

  /// The "watching now" row of [userId]: the updates already shown in front
  /// (`watchingUpdateKey`) and the turn of the others (media ids).
  Future<({Set<String> seen, List<int> rotation})> loadWatchingRow(
    int userId,
  ) async {
    final saved = await _storage.getWatchingRow(userId);
    return (
      seen: saved.seen.toSet(),
      rotation: saved.rotation.map(int.tryParse).whereType<int>().toList(),
    );
  }

  Future<void> saveWatchingRow(
    int userId, {
    required Set<String> seen,
    required List<int> rotation,
  }) => _storage.saveWatchingRow(
    userId,
    seen: seen.toList(),
    rotation: [for (final id in rotation) '$id'],
  );
}
