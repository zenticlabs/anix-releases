import 'dart:async';

import 'package:anix/data/repositories/feed_preferences_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/feed_activity_deck_group.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/feed_changes.dart';
import 'package:anix/ui/features/feed/view_models/feed_selection.dart';
import 'package:anix/ui/features/feed/view_models/watching_now_turns.dart';
import 'package:flutter/foundation.dart';

/// What one tab of the feed has loaded; page 0: nothing yet.
typedef _Loaded = ({List<FeedActivityItem> items, int page, bool hasNextPage});

class FeedViewModel extends ChangeNotifier
    with SafeChangeNotifier, FeedSelection, WatchingNowTurns, FeedChanges {
  FeedViewModel({
    required this._userRepository,
    required MediaRepository mediaRepository,
    required this._authViewModel,
    this.feedPreferences,
  }) {
    listenToChanges(_userRepository, mediaRepository);
  }

  final UserRepository _userRepository;
  final AuthViewModel _authViewModel;

  @override
  final FeedPreferencesRepository? feedPreferences;

  @override
  int? get watchingUserId => _authViewModel.session.userId;

  List<SocialUserSummary> _followingUsers = const [];
  List<SocialUserSummary> get followingUsers => _followingUsers;

  /// Whether what is shown is from an earlier launch, waiting for the fresh
  /// feed.
  bool _isSaved = false;

  List<FeedActivityItem> _activities = const [];
  @override
  List<FeedActivityItem> get activities => _activities;

  List<FeedActivityItem>? _cachedGroupSource;
  List<FeedActivityDeckGroup> _cachedGroups = const [];

  List<FeedActivityDeckGroup> get groupedActivities {
    if (!identical(_cachedGroupSource, _activities)) {
      _cachedGroupSource = _activities;
      _cachedGroups = FeedActivityDeckGroup.groupForFeed(_activities);
    }
    return _cachedGroups;
  }

  bool _friendsOnly = false;

  /// Whether the list leaves out the viewer's own activities.
  bool get friendsOnly => _friendsOnly;

  /// The tab that is not shown, as it was left; null until it is loaded.
  _Loaded? _otherTab;

  int _page = 1;
  bool _hasNextPage = false;
  bool get hasNextPage => _hasNextPage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _isPostingStatus = false;
  bool get isPostingStatus => _isPostingStatus;

  Object? _error;
  Object? get error => _error;

  Object? _loadMoreError;
  Object? get loadMoreError => _loadMoreError;

  int _feedRequestId = 0;
  int _activityRequestId = 0;
  final Set<int> _likingIds = <int>{};
  final Set<int> _subscribingIds = <int>{};
  final Set<int> _deletingIds = <int>{};

  @override
  bool isOwnActivity(FeedActivityItem item) =>
      _authViewModel.session.isViewer(item.user);

  /// Switches between everyone's activities and only those of who the viewer
  /// follows. Going back to a loaded tab costs no request.
  Future<void> setFriendsOnly(bool value) async {
    if (_friendsOnly == value || isDeletingSelected) return;
    final left = (items: _activities, page: _page, hasNextPage: _hasNextPage);
    // The other tab's own items show at once while its first page loads.
    final next =
        _otherTab ??
        (
          items: value
              ? _activities.where((a) => !isOwnActivity(a)).toList()
              : const <FeedActivityItem>[],
          page: 0,
          hasNextPage: true,
        );
    _friendsOnly = value;
    _otherTab = left.page == 0 ? null : left;
    _activities = next.items;
    _page = next.page;
    _hasNextPage = next.hasNextPage;
    _activityRequestId++;
    _isLoadingMore = false;
    _loadMoreError = null;
    clearSelection();
    notifyListeners();
    if (_page == 0) await loadMoreActivities();
  }

  Future<int> _viewerId() async =>
      _authViewModel.session.userId ??
      await _userRepository.getUserIdByName(_authViewModel.session.username);

  @override
  Future<void> loadFeed({bool force = false}) async {
    final session = _authViewModel.session;
    if (!session.isAuthenticated) return;
    if (!force &&
        (_isLoading ||
            (!followsStale &&
                _activities.isNotEmpty &&
                _followingUsers.isNotEmpty &&
                !_isSaved))) {
      return;
    }

    final requestId = ++_feedRequestId;
    _activityRequestId++;
    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    _loadMoreError = null;
    notifyListeners();
    if (_activities.isEmpty && !force) unawaited(_showSavedFeed(requestId));

    var reloadsForFollows = false;
    try {
      final friendsOnly = _friendsOnly;
      latestStale = false;
      reloadsForFollows = followsStale;
      followsStale = false;
      final userId = await _viewerId();

      final results = await Future.wait([
        // One request per 50 people: reuse it on refresh (follow changes made
        // here invalidate it).
        _userRepository.getFollowingUsers(userId),
        _userRepository.getFollowingCurrentMedia(
          excludeUserId: userId,
          excludeUsername: session.username,
          forceRefresh: force,
        ),
        _userRepository.getFollowingActivities(
          excludeUserId: friendsOnly ? userId : null,
          forceRefresh: force,
        ),
      ]);

      await loadWatchingTurns();
      if (requestId != _feedRequestId) return;
      _activityRequestId++;
      _isLoadingMore = false;
      _followingUsers = results[0] as List<SocialUserSummary>;
      showWatching(
        results[1] as List<FollowingMediaGroup>,
        // Taking over from the saved row must not shuffle it again.
        keepOrder: _isSaved && !force,
      );
      _isSaved = false;
      final activityPage = results[2] as FeedActivitiesPage;
      if (friendsOnly == _friendsOnly) {
        _otherTab = null;
        _activities = activityPage.items;
        _hasNextPage = activityPage.hasNextPage;
        _page = activityPage.currentPage;
      } else {
        // Switched tabs meanwhile: the one shown still has to load.
        _otherTab = (
          items: activityPage.items,
          page: activityPage.currentPage,
          hasNextPage: activityPage.hasNextPage,
        );
      }
    } catch (e) {
      if (requestId != _feedRequestId) return;
      _error = e;
      // Tried again when the tab is next opened.
      if (reloadsForFollows) followsStale = true;
    } finally {
      if (requestId == _feedRequestId) {
        _isLoading = false;
        notifyListeners();
        if (_error == null &&
            (_page == 0 || groupedActivities.length < cardsPerLoad)) {
          unawaited(loadMoreActivities(optional: _page > 0));
        }
      }
    }
  }

  /// Shows the feed of an earlier launch until the fresh one arrives.
  Future<void> _showSavedFeed(int requestId) async {
    final session = _authViewModel.session;
    final userId = session.userId;
    if (userId == null || _friendsOnly) return;
    final (users, watching, page) = await (
      _userRepository.savedFollowingUsers(userId),
      _userRepository.savedFollowingCurrentMedia(
        excludeUserId: userId,
        excludeUsername: session.username,
      ),
      _userRepository.savedFollowingActivities(),
    ).wait;
    await loadWatchingTurns();
    if (requestId != _feedRequestId ||
        users == null ||
        watching == null ||
        page == null ||
        _friendsOnly ||
        _activities.isNotEmpty ||
        _followingUsers.isNotEmpty) {
      return;
    }
    _followingUsers = users;
    showWatching(watching);
    _activities = page.items;
    _hasNextPage = page.hasNextPage;
    _page = page.currentPage;
    _isSaved = true;
    notifyListeners();
  }

  /// Brings in what is new since the last load (1 point), keeping the pages
  /// already loaded. Fails silently and stays stale: pulling to refresh shows
  /// the error.
  @override
  Future<void> refreshLatestIfStale() async {
    if (!latestStale || _isLoading) return;
    if (_friendsOnly) {
      // Nothing of the viewer's here: the other tab reloads when opened.
      _otherTab = null;
      latestStale = false;
      return;
    }
    if (_page == 0 || _activities.isEmpty) return;
    latestStale = false;
    final feedId = _feedRequestId;
    try {
      final latest = await _userRepository.getFollowingActivities(
        forceRefresh: true,
        optional: true,
      );
      if (feedId != _feedRequestId || latest.items.isEmpty) return;
      updateLists((items) => _withLatest(items, latest.items), ownOnly: true);
      notifyListeners();
    } catch (_) {
      latestStale = true;
    }
  }

  /// [latest] replaces the part of [items] it covers: AniList may have joined
  /// an update into an earlier activity, or dropped one.
  static List<FeedActivityItem> _withLatest(
    List<FeedActivityItem> items,
    List<FeedActivityItem> latest,
  ) {
    final oldestId = latest.last.id;
    return [...latest, ...items.where((a) => a.id < oldestId)];
  }

  /// Shortest time between two pages loaded by scrolling, so a long scroll
  /// can't spend AniList's per-minute quota.
  static const Duration autoLoadInterval = Duration(seconds: 3);
  DateTime? _lastAutoLoad;

  /// Loads the next page because the list is near its end; returns whether it
  /// started. After a failed page only the button tries again.
  bool autoLoadMore() {
    final last = _lastAutoLoad;
    if (_isLoading ||
        _isLoadingMore ||
        !_hasNextPage ||
        _loadMoreError != null ||
        hasSelection ||
        (last != null && DateTime.now().difference(last) < autoLoadInterval)) {
      return false;
    }
    _lastAutoLoad = DateTime.now();
    unawaited(loadMoreActivities(optional: true));
    return true;
  }

  /// Cards each load aims to add: dozens of updates can join into one card,
  /// so a single page may add almost nothing to the screen.
  static const int cardsPerLoad = 6;

  /// Most pages one load reads to get there (1 point each).
  static const int maxPagesPerLoad = 3;

  /// Loads the next page, and further ones while they add few cards.
  /// [optional]: skipped, with no error, when the request quota is short;
  /// the further pages always are.
  Future<void> loadMoreActivities({bool optional = false}) async {
    final session = _authViewModel.session;
    if (!session.isAuthenticated ||
        _isLoading ||
        _isLoadingMore ||
        !_hasNextPage) {
      return;
    }

    final requestId = ++_activityRequestId;
    final targetCards = groupedActivities.length + cardsPerLoad;
    var isOptional = optional;
    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    try {
      for (var loaded = 0; loaded < maxPagesPerLoad; loaded++) {
        final nextPage = _page + 1;
        final page = await _userRepository.getFollowingActivities(
          page: nextPage,
          excludeUserId: _friendsOnly ? await _viewerId() : null,
          optional: isOptional,
        );
        if (requestId != _activityRequestId) return;
        _activities = page.after(_activities, (a) => a.id);
        // The first page may be newer than what the tab opened with.
        if (nextPage == 1) _activities.sort(_newestFirst);
        _hasNextPage = page.hasNextPage;
        _page = page.currentPage;
        if (!_hasNextPage || groupedActivities.length >= targetCards) break;
        isOptional = true;
        notifyListeners();
      }
    } catch (e) {
      if (requestId != _activityRequestId) return;
      final skipped =
          isOptional &&
          e is AniListException &&
          e.code == AniListErrorCode.rateLimited;
      if (!skipped) _loadMoreError = e;
    } finally {
      if (requestId == _activityRequestId) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> toggleLike(FeedActivityItem item) async {
    if (!_authViewModel.session.isAuthenticated || !_likingIds.add(item.id)) {
      return;
    }
    _updateActivity(item.withLikeToggled());
    try {
      final like = await _userRepository.toggleActivityLike(item.id);
      _updateActivity(
        item.copyWith(isLiked: like.isLiked, likeCount: like.likeCount),
      );
    } catch (_) {
      _updateActivity(item);
      rethrow;
    } finally {
      _likingIds.remove(item.id);
    }
  }

  Future<bool?> toggleSubscription(FeedActivityItem item) async {
    if (!_authViewModel.session.isAuthenticated ||
        !_subscribingIds.add(item.id)) {
      return null;
    }
    final target = !item.isSubscribed;
    _updateActivity(item.copyWith(isSubscribed: target));
    try {
      final confirmed = await _userRepository.toggleActivitySubscription(
        item.id,
        subscribe: target,
      );
      _updateActivity(item.copyWith(isSubscribed: confirmed));
      return confirmed;
    } catch (_) {
      _updateActivity(item);
      rethrow;
    } finally {
      _subscribingIds.remove(item.id);
    }
  }

  Future<FeedActivityItem?> postTextStatus(String text) async {
    if (!_authViewModel.session.isAuthenticated || _isPostingStatus) {
      return null;
    }

    _isPostingStatus = true;
    notifyListeners();
    try {
      final created = await _userRepository.postTextActivity(text: text);
      // The post is the viewer's own: show it where it is listed.
      if (_friendsOnly) await setFriendsOnly(false);
      _activities = [created, ..._activities.where((a) => a.id != created.id)];
      return created;
    } finally {
      _isPostingStatus = false;
      notifyListeners();
    }
  }

  @override
  Future<void> deleteActivity(FeedActivityItem item) async {
    if (!_authViewModel.session.isAuthenticated ||
        _deletingIds.contains(item.id)) {
      return;
    }

    final idx = _activities.indexWhere((a) => a.id == item.id);
    if (idx < 0) return;

    _deletingIds.add(item.id);
    updateLists((items) => items.without(item.id));
    notifyListeners();

    try {
      await _userRepository.deleteActivity(item.id);
    } catch (_) {
      updateLists(
        (items) => [...items, item]..sort(_newestFirst),
        ownOnly: true,
      );
      rethrow;
    } finally {
      _deletingIds.remove(item.id);
      notifyListeners();
    }
  }

  void _updateActivity(FeedActivityItem updated) {
    updateLists(
      (items) => items.any((a) => a.id == updated.id)
          ? [for (final a in items) a.id == updated.id ? updated : a]
          : items,
    );
    notifyListeners();
  }

  /// Applies [change] to both tabs, or with [ownOnly] just to the one that
  /// lists the viewer's activities.
  @override
  void updateLists(
    List<FeedActivityItem> Function(List<FeedActivityItem> items) change, {
    bool ownOnly = false,
  }) {
    if (!ownOnly || !_friendsOnly) _activities = change(_activities);
    final other = _otherTab;
    if (other != null && (!ownOnly || _friendsOnly)) {
      _otherTab = (
        items: change(other.items),
        page: other.page,
        hasNextPage: other.hasNextPage,
      );
    }
  }

  static int _newestFirst(FeedActivityItem a, FeedActivityItem b) {
    final byTime = b.createdAt.compareTo(a.createdAt);
    return byTime != 0 ? byTime : b.id.compareTo(a.id);
  }
}
