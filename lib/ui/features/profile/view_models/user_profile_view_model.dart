import 'dart:math' as math;

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/ui/core/utils/list_filtering.dart';
import 'package:anix/ui/features/profile/view_models/profile_data_view_model.dart';

/// Another user's profile and lists.
class UserProfileViewModel extends ProfileDataViewModel with ListFiltering {
  UserProfileViewModel({
    required this.username,
    required super.userRepository,
    required this._mediaRepository,
    required super.authViewModel,
  });

  final String username;
  final MediaRepository _mediaRepository;

  bool _isTogglingFollow = false;
  bool get isTogglingFollow => _isTogglingFollow;

  MediaType _listType = MediaType.anime;
  MediaType get listType => _listType;

  final Map<MediaType, List<MediaListEntry>> _lists = {};
  final Map<MediaType, bool> _loadingLists = {};
  final Map<MediaType, Object?> _listErrors = {};
  final Map<MediaType, int> _listRequestIds = {};

  List<MediaListEntry> listFor(MediaType type) => _lists[type] ?? const [];
  bool isLoadingList(MediaType type) => _loadingLists[type] ?? false;
  Object? listError(MediaType type) => _listErrors[type];

  @override
  List<MediaListEntry> get allEntries => listFor(_listType);

  @override
  Future<Map<int, Set<String>>> readListTags() => _mediaRepository.getListTags(
    userName: data?.profile.name ?? username,
    type: _listType,
  );

  Future<void> loadProfile({bool force = false}) async {
    if (!force && (isLoading || data != null)) return;
    await fetchProfile(username, force: force);
  }

  void setListType(MediaType type) {
    if (_listType == type) return;
    _listType = type;
    resetFilters();
    notifyListeners();
    loadUserList(type);
  }

  Future<void> loadUserList(MediaType type, {bool force = false}) async {
    if (!force && (_loadingLists[type] == true || _lists.containsKey(type))) {
      return;
    }
    final reqId = (_listRequestIds[type] ?? 0) + 1;
    _listRequestIds[type] = reqId;
    _loadingLists[type] = true;
    _listErrors[type] = null;
    notifyListeners();

    try {
      final canonicalName = data?.profile.name ?? username;
      final entries = await _mediaRepository.getVisibleUserList(
        userName: canonicalName,
        type: type,
        forceRefresh: force,
      );
      if (_listRequestIds[type] != reqId) return;
      _lists[type] = entries;
    } catch (e) {
      if (_listRequestIds[type] != reqId) return;
      _listErrors[type] = e;
    } finally {
      if (_listRequestIds[type] == reqId) {
        _loadingLists[type] = false;
        notifyListeners();
      }
    }
  }

  static FullUserProfileData _following(
    FullUserProfileData profile,
    bool isFollowing,
  ) => profile.isFollowing == isFollowing
      ? profile
      : profile.copyWith(
          isFollowing: isFollowing,
          followersCount: math.max(
            0,
            profile.followersCount + (isFollowing ? 1 : -1),
          ),
        );

  /// The same person may be open twice, one screen over the other.
  @override
  FullUserProfileData withChange(
    FullUserProfileData current,
    SocialChange change,
  ) => switch (change) {
    FollowChanged(:final userId, :final isFollowing)
        when userId == current.profile.id =>
      _following(current, isFollowing),
    _ => super.withChange(current, change),
  };

  Future<bool?> toggleFollow() async {
    final current = data;
    if (current == null ||
        !authViewModel.session.isAuthenticated ||
        _isTogglingFollow) {
      return null;
    }
    _isTogglingFollow = true;
    data = _following(current, !current.isFollowing);
    notifyListeners();

    try {
      final serverFollowing = await userRepository.toggleFollow(
        current.profile.id,
      );
      data = data?.copyWith(isFollowing: serverFollowing);
      return serverFollowing;
    } catch (_) {
      data = current;
      rethrow;
    } finally {
      _isTogglingFollow = false;
      notifyListeners();
    }
  }
}
