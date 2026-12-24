import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/feed_audience.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/features/feed/view_models/watching_now_turns.dart';
import 'package:flutter/foundation.dart';

/// Who the viewer follows, as the Feed needs them: the first page, how many
/// there are, and the few one tap away: the pinned ones (kept on the device),
/// then who posted last.
mixin FeedFriends on ChangeNotifier, WatchingNowTurns {
  /// The most shortcuts, unless more friends are pinned.
  static const int shortcutCount = 8;

  FeedAudience get audience;
  bool isOwnActivity(FeedActivityItem item);

  List<SocialUserSummary> _followingUsers = const [];
  List<SocialUserSummary> get followingUsers => _followingUsers;

  int _friendsTotal = 0;
  int get friendsTotal => math.max(_friendsTotal, _followingUsers.length);

  List<SocialUserSummary> _posters = const [];

  /// The friends with something in the activities loaded, the latest first.
  List<SocialUserSummary> get recentPosters => _posters;

  List<SocialUserSummary> _pinned = const [];
  List<SocialUserSummary> get pinnedFriends => _pinned;
  Future<void>? _pinnedLoading;

  bool isPinned(int userId) => _pinned.any((friend) => friend.id == userId);

  /// The friends one tap away; the one shown is always among them.
  List<SocialUserSummary> get friendShortcuts {
    final shown = audience.friend;
    final byId = <int, SocialUserSummary>{};
    for (final friend in [..._pinned, ..._posters, ..._followingUsers]) {
      byId.putIfAbsent(friend.id, () => friend);
    }
    final shortcuts = byId.values
        .take(math.max(shortcutCount, _pinned.length))
        .toList();
    if (shown != null && !shortcuts.any((friend) => friend.id == shown.id)) {
      shortcuts.insert(_pinned.length, shown);
    }
    return shortcuts;
  }

  /// What [userId] is watching, when the row of titles knows it.
  Media? watchingOf(int userId) {
    Media? latest;
    var latestAt = -1;
    for (final group in watchingGroups) {
      for (final entry in group.entries) {
        if (entry.user.id == userId && entry.updatedAt > latestAt) {
          latest = group.media;
          latestAt = entry.updatedAt;
        }
      }
    }
    return latest;
  }

  @protected
  void showFollowing(SocialUsersPage page) {
    _followingUsers = page.items;
    _friendsTotal = page.total ?? page.items.length;
    _refreshPinned(page.items);
  }

  /// Takes who posted from [items]; [fresh] ones replace what was known.
  @protected
  void notePosters(List<FeedActivityItem> items, {required bool fresh}) {
    final byId = {
      if (!fresh)
        for (final friend in _posters) friend.id: friend,
    };
    for (final item in items) {
      if (!isOwnActivity(item)) byId.putIfAbsent(item.user.id, () => item.user);
    }
    _posters = byId.values.toList();
    _refreshPinned(_posters);
  }

  /// Pinned friends may have changed name or picture since.
  void _refreshPinned(List<SocialUserSummary> latest) {
    if (_pinned.isEmpty) return;
    final byId = {for (final friend in latest) friend.id: friend};
    _pinned = [for (final friend in _pinned) byId[friend.id] ?? friend];
  }

  /// Reads the pinned friends once.
  @protected
  Future<void> loadPinnedFriends() => _pinnedLoading ??= () async {
    final userId = watchingUserId;
    if (userId == null) return;
    _pinned = await feedPreferences?.loadPinnedFriends(userId) ?? const [];
  }();

  void togglePin(SocialUserSummary friend) {
    _pinned = isPinned(friend.id)
        ? _pinned.where((other) => other.id != friend.id).toList()
        : [..._pinned, friend];
    notifyListeners();
    _savePinned();
  }

  /// The viewer stopped following [userId].
  @protected
  void forgetFriend(int userId) {
    bool stays(SocialUserSummary friend) => friend.id != userId;
    final wasPinned = isPinned(userId);
    if (_followingUsers.any((friend) => friend.id == userId)) {
      _friendsTotal = math.max(0, _friendsTotal - 1);
    }
    _pinned = _pinned.where(stays).toList();
    _posters = _posters.where(stays).toList();
    _followingUsers = _followingUsers.where(stays).toList();
    if (wasPinned) _savePinned();
  }

  void _savePinned() {
    final userId = watchingUserId;
    if (userId == null) return;
    unawaited(feedPreferences?.savePinnedFriends(userId, _pinned));
  }
}
