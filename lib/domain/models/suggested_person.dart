import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// Someone the viewer may want to follow, and the titles both have.
class SuggestedPerson {
  const SuggestedPerson({required this.user, required this.shared});

  final SocialUserSummary user;
  final List<Media> shared;

  static const int maxPeople = 20;

  /// The titles to look for others on: those the viewer is on now, the latest
  /// first.
  static List<int> titlesToMatch(Iterable<MediaListEntry> entries) {
    final current =
        entries
            .where(
              (entry) =>
                  entry.status == MediaListStatus.current ||
                  entry.status == MediaListStatus.repeating,
            )
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return [for (final entry in current.take(30)) entry.media.id];
  }

  /// From the latest list [updates] of titles the viewer has: who shares more
  /// of them first, then who has the least common one, as nearly everybody
  /// has the title of the moment.
  static List<SuggestedPerson> fromUpdates(
    Iterable<Map<String, dynamic>> updates, {
    required int viewerId,
  }) {
    final users = <int, SocialUserSummary>{};
    final shared = <int, Map<int, Media>>{};
    final people = <int, Set<int>>{};
    for (final update in updates) {
      final userJson = update.object('user');
      final user = SocialUserSummary.fromJson(userJson);
      final media = Media.fromJson(update.object('media'));
      if (user.id <= 0 ||
          media.id <= 0 ||
          user.id == viewerId ||
          user.isFollowing ||
          userJson.flag('isBlocked')) {
        continue;
      }
      users[user.id] = user;
      (shared[user.id] ??= {})[media.id] = media;
      (people[media.id] ??= {}).add(user.id);
    }
    int rarest(int userId) => shared[userId]!.keys
        .map((id) => people[id]!.length)
        .reduce((a, b) => a < b ? a : b);
    final order = users.keys.indexed.toList()
      ..sort((a, b) {
        final byShared = shared[b.$2]!.length.compareTo(shared[a.$2]!.length);
        if (byShared != 0) return byShared;
        final byRarity = rarest(a.$2).compareTo(rarest(b.$2));
        return byRarity != 0 ? byRarity : a.$1.compareTo(b.$1);
      });
    return [
      for (final (_, id) in order.take(maxPeople))
        SuggestedPerson(
          user: users[id]!,
          shared: shared[id]!.values.toList()
            ..sort(
              (a, b) => people[a.id]!.length.compareTo(people[b.id]!.length),
            ),
        ),
    ];
  }
}
