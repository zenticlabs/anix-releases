import 'dart:math' as math;

import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/foundation.dart';

/// State of one activity's replies sheet: the activity (likes, reply count),
/// its paged replies, and the viewer's reply/like/delete actions.
///
/// Screens that list the activity learn what changed from
/// `UserRepository.changes`. Action failures land in [actionError] (shown
/// inline); load failures in [error].
class ActivityRepliesViewModel extends ChangeNotifier with SafeChangeNotifier {
  ActivityRepliesViewModel({
    required this._userRepository,
    required this._authViewModel,
    required FeedActivityItem initialItem,
  }) : _activity = initialItem;

  final UserRepository _userRepository;
  final AuthViewModel _authViewModel;

  FeedActivityItem _activity;
  List<ActivityReplyItem> _replies = const [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSending = false;
  bool _isTogglingActivityLike = false;
  bool _isTogglingSubscription = false;
  bool _isDeletingActivity = false;
  bool _hasNextPage = false;
  int _currentPage = 1;
  int _mutationEpoch = 0;
  Object? _error;
  Object? _actionError;
  final Set<int> _likingReplyIds = <int>{};
  final Set<int> _deletingReplyIds = <int>{};

  FeedActivityItem get activity => _activity;
  List<ActivityReplyItem> get replies => _replies;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSending => _isSending;
  bool get isDeletingActivity => _isDeletingActivity;
  bool get hasNextPage => _hasNextPage;
  Object? get error => _error;
  Object? get actionError => _actionError;
  bool get isAuthenticated => _authViewModel.session.isAuthenticated;
  bool isDeletingReply(int replyId) => _deletingReplyIds.contains(replyId);

  /// First load: shows a spinner only when the feed said there are replies;
  /// otherwise shows the empty state and syncs silently.
  void start() {
    if (_activity.replyCount > 0) {
      _isLoading = true;
      loadReplies();
    } else {
      loadReplies(silent: true);
    }
  }

  Future<void> loadReplies({
    bool forceRefresh = false,
    bool silent = false,
  }) async {
    final startEpoch = _mutationEpoch;
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final page = await _userRepository.getActivityReplies(
        _activity.id,
        forceRefresh: forceRefresh,
      );
      if (silent && startEpoch != _mutationEpoch) return;
      _replies = page.items;
      _hasNextPage = page.hasNextPage;
      _currentPage = page.currentPage;
      _isLoading = false;
      notifyListeners();
      // AniList's own total of the pages is made up (always 5000).
      final count = page.items.length;
      if (page.hasNextPage
          ? count > _activity.replyCount
          : count != _activity.replyCount) {
        _setReplyCount(count);
      }
    } catch (e) {
      if (silent) return;
      _error = e;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreReplies() async {
    if (_isLoadingMore || !_hasNextPage) return;
    _isLoadingMore = true;
    notifyListeners();
    try {
      final page = await _userRepository.getActivityReplies(
        _activity.id,
        page: _currentPage + 1,
      );
      _replies = page.after(_replies, (r) => r.id);
      _hasNextPage = page.hasNextPage;
      _currentPage = page.currentPage;
      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _isLoadingMore = false;
      _actionError = e;
      notifyListeners();
    }
  }

  /// Posts [text] as a reply; returns whether it was posted.
  Future<bool> submitReply(String text) async {
    final trimmed = text.trim();
    if (!isAuthenticated || _isSending || trimmed.isEmpty) return false;
    _isSending = true;
    _actionError = null;
    notifyListeners();

    try {
      final reply = await _userRepository.postActivityReply(
        _activity.id,
        text: trimmed,
      );
      _mutationEpoch++;
      _replies = [..._replies, reply];
      _isSending = false;
      notifyListeners();
      _setReplyCount(_activity.replyCount + 1);
      return true;
    } catch (e) {
      _isSending = false;
      _actionError = e;
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleActivityLike() async {
    if (!isAuthenticated || _isTogglingActivityLike) return;
    _isTogglingActivityLike = true;
    final previous = _activity;
    _updateActivity(previous.withLikeToggled());

    try {
      final res = await _userRepository.toggleActivityLike(previous.id);
      _updateActivity(
        previous.copyWith(isLiked: res.isLiked, likeCount: res.likeCount),
      );
    } catch (e) {
      _updateActivity(previous);
      _actionError = e;
      notifyListeners();
    } finally {
      _isTogglingActivityLike = false;
    }
  }

  /// Turns this activity's notifications on or off; returns the new state, or
  /// null when it failed or was already running.
  Future<bool?> toggleSubscription() async {
    if (!isAuthenticated || _isTogglingSubscription) return null;
    _isTogglingSubscription = true;
    final target = !_activity.isSubscribed;
    _updateActivity(_activity.copyWith(isSubscribed: target));

    try {
      final confirmed = await _userRepository.toggleActivitySubscription(
        _activity.id,
        subscribe: target,
      );
      _updateActivity(_activity.copyWith(isSubscribed: confirmed));
      return confirmed;
    } catch (e) {
      _updateActivity(_activity.copyWith(isSubscribed: !target));
      _actionError = e;
      notifyListeners();
      return null;
    } finally {
      _isTogglingSubscription = false;
    }
  }

  Future<void> toggleReplyLike(ActivityReplyItem reply) async {
    if (!isAuthenticated || _likingReplyIds.contains(reply.id)) return;
    _likingReplyIds.add(reply.id);
    _replaceReply(reply.withLikeToggled());

    try {
      final res = await _userRepository.toggleActivityReplyLike(reply.id);
      _replaceReply(
        reply.copyWith(isLiked: res.isLiked, likeCount: res.likeCount),
      );
    } catch (e) {
      _replaceReply(reply);
      _actionError = e;
      notifyListeners();
    } finally {
      _likingReplyIds.remove(reply.id);
    }
  }

  Future<void> deleteReply(ActivityReplyItem reply) async {
    if (!isAuthenticated || _deletingReplyIds.contains(reply.id)) return;
    _deletingReplyIds.add(reply.id);
    notifyListeners();
    try {
      await _userRepository.deleteActivityReply(reply.id);
      _mutationEpoch++;
      _replies = _replies.where((r) => r.id != reply.id).toList();
      _deletingReplyIds.remove(reply.id);
      notifyListeners();
      _setReplyCount(math.max(0, _activity.replyCount - 1));
    } catch (e) {
      _deletingReplyIds.remove(reply.id);
      _actionError = e;
      notifyListeners();
    }
  }

  /// Deletes the activity itself; returns whether it was deleted.
  Future<bool> deleteActivity() async {
    if (!isAuthenticated || _isDeletingActivity) return false;
    _isDeletingActivity = true;
    notifyListeners();
    try {
      await _userRepository.deleteActivity(_activity.id);
      return true;
    } catch (e) {
      _isDeletingActivity = false;
      _actionError = e;
      notifyListeners();
      return false;
    }
  }

  void clearActionError() {
    if (_actionError == null) return;
    _actionError = null;
    notifyListeners();
  }

  bool isOwnReply(ActivityReplyItem reply) =>
      _authViewModel.session.isViewer(reply.user);

  bool get isOwnActivity => _authViewModel.session.isViewer(_activity.user);

  void _updateActivity(FeedActivityItem next) {
    _activity = next;
    notifyListeners();
  }

  void _setReplyCount(int count) {
    _updateActivity(_activity.copyWith(replyCount: count));
    _userRepository.reportReplyCount(_activity.id, count);
  }

  void _replaceReply(ActivityReplyItem updated) {
    _replies = [for (final r in _replies) r.id == updated.id ? updated : r];
    notifyListeners();
  }
}
