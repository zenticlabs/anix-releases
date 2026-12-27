import 'dart:convert';

import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/social_page.dart';
import 'package:anix/domain/models/social_user.dart';

/// What the Feed keeps on the device between launches.
class FeedPreferencesRepository {
  FeedPreferencesRepository({required this._storage});

  final AuthStorageService _storage;

  /// The page the Feed tab was left on.
  Future<SocialPage> loadSocialPage() async =>
      SocialPage.values.asNameMap()[await _storage.getSocialPage()] ??
      SocialPage.feed;

  Future<void> saveSocialPage(SocialPage page) =>
      _storage.saveSocialPage(page.name);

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

  /// The friends [userId] pinned, with name and picture: the Feed only loads
  /// part of who they follow.
  Future<List<SocialUserSummary>> loadPinnedFriends(int userId) async => [
    for (final saved in await _storage.getPinnedFriends(userId))
      ?_pinnedFriend(saved),
  ];

  static SocialUserSummary? _pinnedFriend(String saved) {
    try {
      final json = jsonDecode(saved);
      if (json is! Map<String, dynamic>) return null;
      final user = SocialUserSummary.fromJson(json);
      return user.id > 0 ? user : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> savePinnedFriends(int userId, List<SocialUserSummary> friends) =>
      _storage.savePinnedFriends(userId, [
        for (final friend in friends)
          jsonEncode({
            'id': friend.id,
            'name': friend.name,
            'avatar': {'large': friend.avatarUrl},
          }),
      ]);
}
