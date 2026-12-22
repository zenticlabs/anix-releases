import 'dart:async';

import 'package:anix/data/repositories/feed_preferences_repository.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/utils/watching_now_order.dart';
import 'package:flutter/foundation.dart';

typedef _Turns = ({Set<String> seen, List<int> rotation});

/// The Feed's "watching now" row: a friend's update goes in front once, the
/// other titles take turns in front, one per visit (see [orderWatchingNow]).
/// What was seen and whose turn it is stay on the device.
mixin WatchingNowTurns on ChangeNotifier {
  FeedPreferencesRepository? get feedPreferences;

  /// Whose row it is; null keeps the turns for this launch only.
  int? get watchingUserId;

  List<FollowingMediaGroup> _watchingGroups = const [];
  List<FollowingMediaGroup> get watchingGroups => _watchingGroups;

  int _watchingOrder = 0;

  /// Changes when the titles of [watchingGroups] or their order do: the row
  /// goes back to its start.
  int get watchingOrder => _watchingOrder;

  WatchingNowRow? _row;
  _Turns? _turns;
  Future<void>? _turnsLoading;
  bool _onScreen = false;

  /// Whether the Feed tab is the one shown.
  @protected
  bool get isOnScreen => _onScreen;

  /// Whether the order on screen already moved the turn on.
  bool _turnTaken = false;

  /// Reads the saved turns once, before the row is first ordered.
  Future<void> loadWatchingTurns() => _turnsLoading ??= () async {
    final userId = watchingUserId;
    final preferences = feedPreferences;
    _turns = userId == null || preferences == null
        ? (seen: <String>{}, rotation: <int>[])
        : await preferences.loadWatchingRow(userId);
  }();

  /// Orders [groups]. [keepOrder]: fresh data taking over from saved data
  /// keeps the order on screen.
  @protected
  void showWatching(
    List<FollowingMediaGroup> groups, {
    bool keepOrder = false,
  }) {
    final before = [for (final group in _watchingGroups) group.media.id];
    final turns = _turns;
    final row = orderWatchingNow(
      groups,
      now: DateTime.now(),
      seen: turns?.seen ?? const {},
      rotation: turns?.rotation ?? const [],
      previous: keepOrder ? before : const [],
    );
    _row = row;
    _watchingGroups = [...row.news, ...row.rest, ...row.stale];
    final after = [for (final group in _watchingGroups) group.media.id];
    if (!keepOrder || !listEquals(before, after)) _watchingOrder++;
    if (!keepOrder) _turnTaken = false;
    if (_onScreen) _takeTurn();
  }

  /// The Feed tab came on screen.
  void feedShown() {
    _onScreen = true;
    _takeTurn();
  }

  /// The Feed tab left the screen.
  void feedHidden() => _onScreen = false;

  /// What is in front now counts as seen, and the next visit opens on the
  /// next title in turn.
  void _takeTurn() {
    final row = _row;
    final turns = _turns;
    if (row == null || turns == null || _watchingGroups.isEmpty) return;
    final news = row.news.toSet();
    // Keys of older updates are dropped: they can't come back.
    final seen = {
      for (final group in _watchingGroups)
        if (news.contains(group) ||
            turns.seen.contains(watchingUpdateKey(group)))
          watchingUpdateKey(group),
    };
    final rotation = _turnTaken ? turns.rotation : nextWatchingRotation(row);
    _turnTaken = true;
    if (setEquals(seen, turns.seen) && listEquals(rotation, turns.rotation)) {
      return;
    }
    _turns = (seen: seen, rotation: rotation);
    final userId = watchingUserId;
    final preferences = feedPreferences;
    if (userId == null || preferences == null) return;
    unawaited(
      preferences.saveWatchingRow(userId, seen: seen, rotation: rotation),
    );
  }
}
