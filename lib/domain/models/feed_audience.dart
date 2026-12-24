import 'package:anix/domain/models/feed_models.dart';

/// Whose activities the Feed lists.
class FeedAudience {
  /// Who the viewer follows, and the viewer.
  const FeedAudience.everyone() : includesViewer = true, friend = null;

  /// Only who the viewer follows.
  const FeedAudience.friends() : includesViewer = false, friend = null;

  /// Only one of them.
  const FeedAudience.one(SocialUserSummary this.friend)
    : includesViewer = false;

  final bool includesViewer;
  final SocialUserSummary? friend;

  @override
  bool operator ==(Object other) =>
      other is FeedAudience &&
      other.includesViewer == includesViewer &&
      other.friend?.id == friend?.id;

  @override
  int get hashCode => Object.hash(includesViewer, friend?.id);
}
