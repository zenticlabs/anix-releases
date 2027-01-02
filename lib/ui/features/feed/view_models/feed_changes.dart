import 'dart:async';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/feed_audience.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/ui/features/feed/view_models/feed_selection.dart';
import 'package:anix/ui/features/feed/view_models/watching_now_turns.dart';
import 'package:flutter/foundation.dart';

/// Keeps the Feed up to date with what the viewer does on any screen: edits
/// its activities at once, and reads again what only AniList knows.
mixin FeedChanges on FeedSelection, WatchingNowTurns {
  /// How long to wait after a change, so a few in a row (or an undo) cost
  /// one request.
  static const Duration delay = Duration(milliseconds: 1500);
  Timer? _timer;

  late final StreamSubscription<SocialChange> _socialChanges;
  late final StreamSubscription<void> _savedEntries;

  /// The viewer's list changed, which may have posted an activity: the newest
  /// ones are read again.
  @protected
  bool latestStale = false;

  /// Who the viewer follows changed: the whole feed is read again.
  @protected
  bool followsStale = false;

  /// What the viewer did since what is on its way was asked for.
  final List<SocialChange> _sinceLoad = [];

  /// Call as AniList is asked: [withChangesSinceLoad] counts from here.
  @protected
  void forgetChanges() => _sinceLoad.clear();

  /// [items], which AniList may have answered before the viewer's last
  /// changes, with them made.
  @protected
  List<FeedActivityItem> withChangesSinceLoad(
    List<FeedActivityItem> items, {
    required FeedAudience audience,
  }) => _sinceLoad.fold(
    items,
    (items, change) => switch (change) {
      ActivityChanged() => change.applyTo(items),
      ActivityDeleted(:final activityId) => items.without(activityId),
      ActivityPosted(:final activity) when audience.includesViewer => [
        activity,
        ...items.without(activity.id),
      ],
      _ => items,
    },
  );

  Future<void> loadFeed({bool force = false});

  Future<void> refreshLatestIfStale();

  @protected
  void onUnfollowed(int userId);

  /// Applies [change] to every list of activities loaded.
  @protected
  void updateLists(
    List<FeedActivityItem> Function(List<FeedActivityItem> items) change,
  );

  /// Call once, when the ViewModel is created.
  @protected
  void listenToChanges(UserRepository users, MediaRepository media) {
    _socialChanges = users.changes.listen(_onSocialChange);
    _savedEntries = media.savedEntries.listen((_) {
      latestStale = true;
      _refreshSoon();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _socialChanges.cancel();
    _savedEntries.cancel();
    super.dispose();
  }

  void _onSocialChange(SocialChange change) {
    _sinceLoad.add(change);
    switch (change) {
      case ActivityChanged():
        updateLists(change.applyTo);
        notifyListeners();
      case ActivityDeleted(:final activityId):
        updateLists((items) => items.without(activityId));
        deselect(activityId);
        notifyListeners();
      case FollowChanged(:final userId, :final isFollowing):
        if (!isFollowing) {
          onUnfollowed(userId);
          notifyListeners();
        }
        followsStale = true;
        _refreshSoon();
      case CharacterFavouriteChanged() || StaffFavouriteChanged():
        // The Feed shows neither.
        break;
      case ActivityPosted():
        // Posts are written in the Feed, which lists them itself.
        break;
    }
  }

  /// Reads what a change made outdated if the Feed is on screen; otherwise
  /// the tab does it when it is opened.
  void _refreshSoon() {
    _timer?.cancel();
    if (!isOnScreen) return;
    _timer = Timer(
      delay,
      () => followsStale ? loadFeed() : refreshLatestIfStale(),
    );
  }
}

extension WithoutActivity on List<FeedActivityItem> {
  /// The list itself when it doesn't have the activity.
  List<FeedActivityItem> without(int activityId) =>
      any((a) => a.id == activityId)
      ? where((a) => a.id != activityId).toList()
      : this;
}
