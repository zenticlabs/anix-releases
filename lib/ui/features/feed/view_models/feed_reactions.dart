import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:flutter/foundation.dart';

/// Likes and notifications of activities, shown before AniList confirms them:
/// in the Feed, on a profile and above the replies.
mixin FeedReactions on ChangeNotifier {
  @protected
  UserRepository get userRepository;

  @protected
  bool get isSignedIn;

  /// Makes [change] to the activity as it is now. An answer takes a while:
  /// putting back the one that was tapped would undo what changed since.
  @protected
  void changeActivity(ActivityChanged change);

  final Set<int> _likingIds = <int>{};
  final Set<int> _subscribingIds = <int>{};

  Future<void> toggleLike(FeedActivityItem item) async {
    if (!isSignedIn || !_likingIds.add(item.id)) return;
    changeActivity(ActivityChanged.like(item.withLikeToggled()));
    try {
      final like = await userRepository.toggleActivityLike(item.id);
      changeActivity(
        ActivityChanged(
          item.id,
          isLiked: like.isLiked,
          likeCount: like.likeCount,
        ),
      );
    } catch (_) {
      changeActivity(ActivityChanged.like(item));
      rethrow;
    } finally {
      _likingIds.remove(item.id);
    }
  }

  Future<bool?> toggleSubscription(FeedActivityItem item) async {
    if (!isSignedIn || !_subscribingIds.add(item.id)) return null;
    final target = !item.isSubscribed;
    changeActivity(ActivityChanged(item.id, isSubscribed: target));
    try {
      final confirmed = await userRepository.toggleActivitySubscription(
        item.id,
        subscribe: target,
      );
      changeActivity(ActivityChanged(item.id, isSubscribed: confirmed));
      return confirmed;
    } catch (_) {
      changeActivity(ActivityChanged(item.id, isSubscribed: !target));
      rethrow;
    } finally {
      _subscribingIds.remove(item.id);
    }
  }
}
