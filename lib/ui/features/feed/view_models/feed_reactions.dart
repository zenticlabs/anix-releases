import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:flutter/foundation.dart';

/// Likes and notifications of the activities listed, shown before AniList
/// confirms them.
mixin FeedReactions on ChangeNotifier {
  @protected
  UserRepository get userRepository;

  @protected
  bool get isSignedIn;

  /// Shows [updated] in place of the activity with its id.
  @protected
  void updateActivity(FeedActivityItem updated);

  final Set<int> _likingIds = <int>{};
  final Set<int> _subscribingIds = <int>{};

  Future<void> toggleLike(FeedActivityItem item) async {
    if (!isSignedIn || !_likingIds.add(item.id)) return;
    updateActivity(item.withLikeToggled());
    try {
      final like = await userRepository.toggleActivityLike(item.id);
      updateActivity(
        item.copyWith(isLiked: like.isLiked, likeCount: like.likeCount),
      );
    } catch (_) {
      updateActivity(item);
      rethrow;
    } finally {
      _likingIds.remove(item.id);
    }
  }

  Future<bool?> toggleSubscription(FeedActivityItem item) async {
    if (!isSignedIn || !_subscribingIds.add(item.id)) return null;
    final target = !item.isSubscribed;
    updateActivity(item.copyWith(isSubscribed: target));
    try {
      final confirmed = await userRepository.toggleActivitySubscription(
        item.id,
        subscribe: target,
      );
      updateActivity(item.copyWith(isSubscribed: confirmed));
      return confirmed;
    } catch (_) {
      updateActivity(item);
      rethrow;
    } finally {
      _subscribingIds.remove(item.id);
    }
  }
}
