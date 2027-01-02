import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/features/profile/view_models/profile_data_view_model.dart';

/// The viewer's own profile.
class ProfileViewModel extends ProfileDataViewModel {
  ProfileViewModel({
    required super.userRepository,
    required super.authViewModel,
  });

  UserProfile? _viewer;

  /// The viewer's profile, from [loadProfile] or the lighter [loadViewer].
  UserProfile? get profile => data?.profile ?? _viewer;

  final Set<int> _deletingIds = <int>{};

  /// Loads just [profile] (score format, favourites) for the screens that
  /// don't show the whole profile: a quarter of [loadProfile]'s quota.
  Future<void> loadViewer() async {
    final session = authViewModel.session;
    if (!session.hasUser || profile != null || isLoading) return;
    unawaited(_showSavedViewer(session.username));
    try {
      final viewer = await userRepository.getUserProfile(session.username);
      _viewer = viewer;
      authViewModel.syncScoreFormat(viewer.scoreFormat);
      notifyListeners();
    } catch (_) {
      // Callers fall back to defaults; the profile tab reports its own errors.
    }
  }

  Future<void> _showSavedViewer(String username) async {
    final saved = await userRepository.savedUserProfile(username);
    if (saved == null || profile != null) return;
    _viewer = saved;
    notifyListeners();
  }

  /// Whether [data] is from an earlier launch, waiting for the fresh one.
  bool _isSaved = false;

  Future<void> _showSavedProfile(String username, int? userId) async {
    if (userId == null) return;
    final saved = await userRepository.savedFullUserProfile(username, userId);
    if (saved == null || data != null) return;
    data = saved;
    _isSaved = true;
    notifyListeners();
  }

  Future<void> loadProfile({bool force = false}) async {
    final session = authViewModel.session;
    if (!session.hasUser) return;
    final shown = data;
    final isFresh =
        shown != null &&
        !_isSaved &&
        shown.profile.name.toLowerCase() == session.username.toLowerCase();
    if (!force && (isLoading || isFresh)) return;
    if (shown == null) {
      unawaited(_showSavedProfile(session.username, session.userId));
    }
    await fetchProfile(session.username, force: force);
  }

  @override
  void onProfileFetched(FullUserProfileData fetched) {
    _isSaved = false;
    authViewModel.syncScoreFormat(fetched.profile.scoreFormat);
  }

  @override
  FullUserProfileData withChange(
    FullUserProfileData current,
    SocialChange change,
  ) => switch (change) {
    ActivityPosted(:final activity) when activityFilter != FeedFilter.lists =>
      current.copyWith(
        activities: [
          activity,
          ...current.activities.where((a) => a.id != activity.id),
        ],
      ),
    FollowChanged(:final isFollowing) => current.copyWith(
      followingCount: math.max(
        0,
        current.followingCount + (isFollowing ? 1 : -1),
      ),
    ),
    CharacterFavouriteChanged(:final character, :final isFavourite) =>
      current.copyWith(
        profile: current.profile.withFavouriteCharacter(
          character.id,
          favourite: isFavourite,
        ),
        favourites: current.favourites.withCharacter(
          character,
          favourite: isFavourite,
        ),
      ),
    StaffFavouriteChanged(:final staff, :final isFavourite) => current.copyWith(
      favourites: current.favourites.withStaff(staff, favourite: isFavourite),
    ),
    _ => super.withChange(current, change),
  };

  @override
  void onChange(SocialChange change) {
    if (change case CharacterFavouriteChanged(
      :final character,
      :final isFavourite,
    )) {
      _viewer = _viewer?.withFavouriteCharacter(
        character.id,
        favourite: isFavourite,
      );
    }
  }

  /// Shows a favourite the viewer just added or removed on a title's screen.
  void applyFavourite(Media media, {required bool favourite}) {
    _viewer = _viewer?.withFavourite(media, favourite: favourite);
    final current = data;
    data = current?.copyWith(
      profile: current.profile.withFavourite(media, favourite: favourite),
      favourites: current.favourites.withFavourite(media, favourite: favourite),
    );
    notifyListeners();
  }

  Future<void> deleteActivity(FeedActivityItem item) async {
    final shown = data?.activities;
    if (shown == null ||
        !authViewModel.session.isAuthenticated ||
        !_deletingIds.add(item.id)) {
      return;
    }
    data = data!.copyWith(
      activities: shown.where((a) => a.id != item.id).toList(),
    );
    notifyListeners();

    try {
      await userRepository.deleteActivity(item.id);
    } catch (_) {
      data = data?.copyWith(
        activities: [
          for (final a in data!.activities)
            if (a.id != item.id) a,
          item,
        ]..sort(FeedActivityItem.newestFirst),
      );
      rethrow;
    } finally {
      _deletingIds.remove(item.id);
      notifyListeners();
    }
  }
}
