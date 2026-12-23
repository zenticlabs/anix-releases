import 'dart:async';

import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/foundation.dart';

/// A user's full profile and its activities: what the viewer's own tab and
/// the other people's screens have in common.
abstract class ProfileDataViewModel extends ChangeNotifier
    with SafeChangeNotifier {
  ProfileDataViewModel({
    required this.userRepository,
    required this.authViewModel,
  }) {
    _changes = userRepository.changes.listen((change) {
      onChange(change);
      final before = _data;
      if (before == null) return;
      _data = withChange(before, change);
      if (!identical(_data, before)) notifyListeners();
    });
  }

  @protected
  final UserRepository userRepository;
  @protected
  final AuthViewModel authViewModel;
  late final StreamSubscription<SocialChange> _changes;

  FullUserProfileData? _data;
  FullUserProfileData? get data => _data;
  @protected
  set data(FullUserProfileData? value) => _data = value;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Object? _error;
  Object? get error => _error;

  Object? _activityError;
  Object? get activityError => _activityError;

  FeedFilter _activityFilter = FeedFilter.all;
  FeedFilter get activityFilter => _activityFilter;

  /// The filter of the activities shown, to go back to when a new one fails.
  FeedFilter _shownActivityFilter = FeedFilter.all;
  int _activityPage = 1;

  bool _isLoadingActivities = false;
  bool get isLoadingActivities => _isLoadingActivities;

  bool _isLoadingMoreActivities = false;
  bool get isLoadingMoreActivities => _isLoadingMoreActivities;

  int _profileRequestId = 0;
  int _activityRequestId = 0;
  final Set<int> _likingIds = <int>{};

  @override
  void dispose() {
    _changes.cancel();
    super.dispose();
  }

  /// [current] after something the viewer did, here or on another screen;
  /// itself when it is not affected.
  /// Called with every change, even before there is a profile.
  @protected
  void onChange(SocialChange change) {}

  @protected
  @mustCallSuper
  FullUserProfileData withChange(
    FullUserProfileData current,
    SocialChange change,
  ) {
    final before = current.activities;
    final after = switch (change) {
      ActivityChanged() => change.applyTo(before),
      ActivityDeleted(:final activityId)
          when before.any((a) => a.id == activityId) =>
        before.where((a) => a.id != activityId).toList(),
      _ => before,
    };
    return identical(after, before)
        ? current
        : current.copyWith(activities: after);
  }

  /// Called with a fresh profile, before the listeners.
  @protected
  void onProfileFetched(FullUserProfileData fetched) {}

  @protected
  Future<void> fetchProfile(String username, {bool force = false}) async {
    final requestId = ++_profileRequestId;
    _dropActivityRequests();
    _isLoading = true;
    _error = null;
    _activityError = null;
    notifyListeners();

    try {
      final fetched = await userRepository.getFullUserProfile(
        username,
        forceRefresh: force,
      );
      if (requestId != _profileRequestId) return;
      _dropActivityRequests();
      _data = fetched;
      _activityFilter = FeedFilter.all;
      _shownActivityFilter = FeedFilter.all;
      _activityPage = 1;
      onProfileFetched(fetched);
    } catch (e) {
      if (requestId != _profileRequestId) return;
      _error = e;
    } finally {
      if (requestId == _profileRequestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void _dropActivityRequests() {
    _activityRequestId++;
    _isLoadingActivities = false;
    _isLoadingMoreActivities = false;
  }

  Future<void> setActivityFilter(FeedFilter filter) async {
    if (_activityFilter == filter || _isLoading || _data == null) return;
    _activityFilter = filter;
    await _loadActivities(more: false);
  }

  Future<void> loadMoreActivities() async {
    if (_isLoading ||
        _isLoadingActivities ||
        _isLoadingMoreActivities ||
        _data?.activitiesHasNextPage != true) {
      return;
    }
    await _loadActivities(more: true);
  }

  /// Loads the first page of [activityFilter], or the next one ([more]).
  Future<void> _loadActivities({required bool more}) async {
    final requestId = ++_activityRequestId;
    _isLoadingActivities = !more;
    _isLoadingMoreActivities = more;
    _activityError = null;
    notifyListeners();

    try {
      final page = await userRepository.getUserFeedActivities(
        _data!.profile.id,
        page: more ? _activityPage + 1 : 1,
        filter: _activityFilter,
      );
      if (requestId != _activityRequestId) return;
      _shownActivityFilter = _activityFilter;
      _activityPage = page.currentPage;
      _data = _data!.copyWith(
        activities: more
            ? page.after(_data!.activities, (a) => a.id)
            : page.items,
        activitiesHasNextPage: page.hasNextPage,
      );
    } catch (e) {
      if (requestId != _activityRequestId) return;
      _activityFilter = _shownActivityFilter;
      _activityError = e;
    } finally {
      if (requestId == _activityRequestId) {
        _isLoadingActivities = false;
        _isLoadingMoreActivities = false;
        notifyListeners();
      }
    }
  }

  Future<void> toggleLike(FeedActivityItem item) async {
    if (_data == null ||
        !authViewModel.session.isAuthenticated ||
        !_likingIds.add(item.id)) {
      return;
    }
    _updateActivity(item.withLikeToggled());
    try {
      final like = await userRepository.toggleActivityLike(item.id);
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

  /// Replaces the activity with the id of [updated], if it is listed.
  void _updateActivity(FeedActivityItem updated) {
    final activities = _data?.activities ?? const [];
    if (activities.every((a) => a.id != updated.id)) return;
    _data = _data!.copyWith(
      activities: [
        for (final a in activities) a.id == updated.id ? updated : a,
      ],
    );
    notifyListeners();
  }
}
