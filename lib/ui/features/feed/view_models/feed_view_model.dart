import 'dart:async';

import 'package:anix/data/repositories/feed_preferences_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/feed_activity_deck_group.dart';
import 'package:anix/domain/models/feed_audience.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/domain/utils/feed_picture.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/feed_changes.dart';
import 'package:anix/ui/features/feed/view_models/feed_friends.dart';
import 'package:anix/ui/features/feed/view_models/feed_reactions.dart';
import 'package:anix/ui/features/feed/view_models/feed_selection.dart';
import 'package:anix/ui/features/feed/view_models/watching_now_turns.dart';
import 'package:flutter/foundation.dart';

/// What the feed has loaded of one audience; page 0: nothing yet.
typedef _Loaded = ({List<FeedActivityItem> items, int page, bool hasNextPage});

class FeedViewModel extends ChangeNotifier
    with
        SafeChangeNotifier,
        FeedSelection,
        WatchingNowTurns,
        FeedFriends,
        FeedReactions,
        FeedChanges {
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
  UserRepository get userRepository => _userRepository;

  @override
  bool get isSignedIn => _authViewModel.session.isAuthenticated;

  @override
  final FeedPreferencesRepository? feedPreferences;

  @override
  int? get watchingUserId => _authViewModel.session.userId;

  /// Whether AniList answered with the feed already, even an empty one: until
  /// then what shows, if anything, is from an earlier launch.
  bool _hasLoaded = false;

  List<FeedActivityItem> _activities = const [];
  @override
  List<FeedActivityItem> get activities => _activities;

  /// The title whose picture is on top; picking a friend does not change it.
  Media? get pictureTitle => feedPictureTitle(
    watchingGroups,
    _audience == _everyone
        ? _activities
        : _others[_everyone]?.items ?? _activities,
  );

  List<FeedActivityItem>? _cachedGroupSource;
  List<FeedActivityDeckGroup> _cachedGroups = const [];

  List<FeedActivityDeckGroup> get groupedActivities {
    if (!identical(_cachedGroupSource, _activities)) {
      _cachedGroupSource = _activities;
      _cachedGroups = FeedActivityDeckGroup.groupForFeed(_activities);
    }
    return _cachedGroups;
  }

  static const _everyone = FeedAudience.everyone();
  FeedAudience _audience = _everyone;

  @override
  FeedAudience get audience => _audience;

  /// The audiences that are not shown, as they were left.
  final Map<FeedAudience, _Loaded> _others = {};

  int _page = 1;
  bool _hasNextPage = false;
  bool get hasNextPage => _hasNextPage;

  /// Whether the feed was ever asked for: it waits for its tab to open.
  bool get hasAsked => _feedRequestId > 0;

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
  final Set<int> _deletingIds = <int>{};

  @override
  bool isOwnActivity(FeedActivityItem item) =>
      _authViewModel.session.isViewer(item.user);

  /// Lists the activities of [audience]. Going back to a loaded one costs no
  /// request.
  Future<void> showAudience(FeedAudience audience) async {
    if (_audience == audience || isDeletingSelected) return;
    if (_page > 0) {
      _others[_audience] = (
        items: _activities,
        page: _page,
        hasNextPage: _hasNextPage,
      );
    }
    final next =
        _others.remove(audience) ??
        (items: _alreadyLoaded(audience), page: 0, hasNextPage: true);
    _audience = audience;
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

  /// What another audience already brought of [audience], to show at once
  /// while its first page loads.
  List<FeedActivityItem> _alreadyLoaded(FeedAudience audience) {
    if (audience.includesViewer) return const [];
    final friend = audience.friend;
    final loaded = _others[_everyone]?.items ?? _activities;
    return [
      for (final item in loaded)
        if (friend == null ? !isOwnActivity(item) : item.user.id == friend.id)
          item,
    ];
  }

  Future<FeedActivitiesPage> _readActivities(
    FeedAudience audience, {
    int page = 1,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    final friend = audience.friend;
    if (friend != null) {
      return _userRepository.getUserFeedActivities(
        friend.id,
        page: page,
        perPage: 50,
        forceRefresh: forceRefresh,
        optional: optional,
      );
    }
    return _userRepository.getFollowingActivities(
      page: page,
      excludeUserId: audience.includesViewer ? null : await _viewerId(),
      forceRefresh: forceRefresh,
      optional: optional,
    );
  }

  Future<int> _viewerId() async =>
      _authViewModel.session.userId ??
      await _userRepository.getUserIdByName(_authViewModel.session.username);

  @override
  Future<void> loadFeed({bool force = false}) async {
    final session = _authViewModel.session;
    if (!session.isAuthenticated) return;
    if (!force && (_isLoading || _hasLoaded && !followsStale)) return;

    final requestId = ++_feedRequestId;
    _activityRequestId++;
    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    _loadMoreError = null;
    notifyListeners();
    if (_activities.isEmpty && !force) unawaited(_showSavedFeed(requestId));

    final wasLatestStale = latestStale;
    var reloadsForFollows = false;
    try {
      final audience = _audience;
      forgetChanges();
      latestStale = false;
      reloadsForFollows = followsStale;
      followsStale = false;
      final userId = await _viewerId();

      final results = await Future.wait([
        // Reused on refresh: follow changes made here invalidate it.
        _userRepository.getFollowingUsersPage(userId),
        _userRepository.getFollowingCurrentMedia(
          excludeUserId: userId,
          excludeUsername: session.username,
          forceRefresh: force,
        ),
        _readActivities(audience, forceRefresh: force),
      ]);

      await (loadWatchingTurns(), loadPinnedFriends()).wait;
      if (requestId != _feedRequestId) return;
      _activityRequestId++;
      _isLoadingMore = false;
      showFollowing(results[0] as SocialUsersPage);
      showWatching(
        results[1] as List<FollowingMediaGroup>,
        // Taking over from the saved row must not shuffle it again.
        keepOrder: !_hasLoaded && !force,
      );
      _hasLoaded = true;
      final activityPage = results[2] as FeedActivitiesPage;
      if (audience.friend == null) notePosters(activityPage.items, fresh: true);
      final fresh = withChangesSinceLoad(
        activityPage.items,
        audience: audience,
      );
      _others.clear();
      if (audience == _audience) {
        _activities = fresh;
        _hasNextPage = activityPage.hasNextPage;
        _page = activityPage.currentPage;
      } else {
        // Switched meanwhile: the one shown still has to load.
        _others[audience] = (
          items: fresh,
          page: activityPage.currentPage,
          hasNextPage: activityPage.hasNextPage,
        );
      }
    } catch (e) {
      if (requestId != _feedRequestId) return;
      _error = e;
      // Tried again when the tab is next opened.
      if (reloadsForFollows) followsStale = true;
      if (wasLatestStale) latestStale = true;
    } finally {
      if (requestId == _feedRequestId) {
        _isLoading = false;
        notifyListeners();
        if (_error == null &&
            (_page == 0 ||
                _audience.friend == null &&
                    groupedActivities.length < cardsPerLoad)) {
          unawaited(loadMoreActivities(optional: _page > 0));
        }
      }
    }
  }

  /// The pinned friends and what each one is on, from an earlier launch, for
  /// who asks before the Feed is opened. Asks AniList nothing.
  Future<void> showSavedFriends() async {
    if (_isLoading || _activities.isNotEmpty) return;
    await _showSavedFeed(_feedRequestId);
    notifyListeners();
  }

  /// Shows the feed of an earlier launch until the fresh one arrives.
  Future<void> _showSavedFeed(int requestId) async {
    final session = _authViewModel.session;
    final userId = session.userId;
    if (userId == null || _audience != _everyone) return;
    final (users, watching, page) = await (
      _userRepository.savedFollowingUsers(userId),
      _userRepository.savedFollowingCurrentMedia(
        excludeUserId: userId,
        excludeUsername: session.username,
      ),
      _userRepository.savedFollowingActivities(),
    ).wait;
    await (loadWatchingTurns(), loadPinnedFriends()).wait;
    if (requestId != _feedRequestId ||
        users == null ||
        watching == null ||
        page == null ||
        _audience != _everyone ||
        _activities.isNotEmpty ||
        followingUsers.isNotEmpty) {
      return;
    }
    showFollowing(users);
    notePosters(page.items, fresh: true);
    showWatching(watching);
    _activities = page.items;
    _hasNextPage = page.hasNextPage;
    _page = page.currentPage;
    notifyListeners();
  }

  /// Brings in what is new since the last load (1 point), keeping the pages
  /// already loaded. Fails silently and stays stale: pulling to refresh shows
  /// the error.
  @override
  Future<void> refreshLatestIfStale() async {
    if (!latestStale || _isLoading) return;
    if (!_audience.includesViewer) {
      // Nothing of the viewer's here: everyone's reload when shown.
      _others.remove(_everyone);
      latestStale = false;
      return;
    }
    if (_page == 0 || !_hasLoaded) return;
    latestStale = false;
    forgetChanges();
    final feedId = _feedRequestId;
    try {
      final latest = await _userRepository.getFollowingActivities(
        forceRefresh: true,
        optional: true,
      );
      if (feedId != _feedRequestId || latest.items.isEmpty) return;
      updateLists(
        (items) => withChangesSinceLoad(
          _withLatest(items, latest.items),
          audience: _everyone,
        ),
        ownOnly: true,
      );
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

  /// One friend's pages join into few cards: a tap on a face costs 1 point.
  int get _pagesPerLoad => _audience.friend == null ? maxPagesPerLoad : 1;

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
      for (var loaded = 0; loaded < _pagesPerLoad; loaded++) {
        final nextPage = _page + 1;
        final audience = _audience;
        final page = await _readActivities(
          audience,
          page: nextPage,
          optional: isOptional,
        );
        if (requestId != _activityRequestId) return;
        if (audience.friend == null) notePosters(page.items, fresh: false);
        _activities = page.after(_activities, (a) => a.id);
        // The first page may be newer than what the tab opened with.
        if (nextPage == 1) _activities.sort(FeedActivityItem.newestFirst);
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

  Future<FeedActivityItem?> postTextStatus(String text) async {
    if (!_authViewModel.session.isAuthenticated || _isPostingStatus) {
      return null;
    }

    _isPostingStatus = true;
    notifyListeners();
    try {
      final created = await _userRepository.postTextActivity(text: text);
      // The post is the viewer's own: show it where it is listed.
      if (!_audience.includesViewer) await showAudience(_everyone);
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
        (items) =>
            [...items.without(item.id), item]
              ..sort(FeedActivityItem.newestFirst),
        ownOnly: true,
      );
      rethrow;
    } finally {
      _deletingIds.remove(item.id);
      notifyListeners();
    }
  }

  @override
  void changeActivity(ActivityChanged change) {
    updateLists(change.applyTo);
    notifyListeners();
  }

  /// Applies [change] to every audience, or with [ownOnly] just to the one
  /// that lists the viewer's activities.
  @override
  void updateLists(
    List<FeedActivityItem> Function(List<FeedActivityItem> items) change, {
    bool ownOnly = false,
  }) {
    if (!ownOnly || _audience.includesViewer) _activities = change(_activities);
    _others.updateAll(
      (audience, other) => ownOnly && !audience.includesViewer
          ? other
          : (
              items: change(other.items),
              page: other.page,
              hasNextPage: other.hasNextPage,
            ),
    );
  }

  /// Their activities go with them.
  @override
  void onUnfollowed(int userId) {
    forgetFriend(userId);
    updateLists((items) => items.where((a) => a.user.id != userId).toList());
    if (_audience.friend?.id == userId) unawaited(showAudience(_everyone));
  }
}
