import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/repositories/activity_methods.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/media_queries.dart';
import 'package:anix/data/services/queries/user_queries.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/json_reading.dart';

class UserRepository with ActivityMethods {
  UserRepository({
    required AniListGraphqlService graphqlService,
    required this._mediaRepository,
    this._accountOptions,
  }) : _graphql = graphqlService;

  final AniListGraphqlService _graphql;
  final MediaRepository _mediaRepository;
  final AccountOptionsRepository? _accountOptions;

  @override
  AniListGraphqlService get graphql => _graphql;
  @override
  AccountOptionsRepository? get accountOptions => _accountOptions;

  String _cleanUsername(String raw) =>
      raw.trim().replaceFirst(RegExp(r'^@+'), '');

  Future<int> getUserIdByName(String userName) async {
    final cleaned = _cleanUsername(userName);
    final data = await _graphql.query(
      UserQueries.userIdentityQuery,
      variables: {'name': cleaned},
      cacheTtl: const Duration(minutes: 10),
    );
    final userJson = data['User'];
    if (userJson is! Map<String, dynamic>) {
      throw AniListException(AniListErrorCode.userNotFound, detail: cleaned);
    }
    final id = userJson.integer('id');
    if (id <= 0) {
      throw AniListException(AniListErrorCode.userNotFound, detail: cleaned);
    }
    return id;
  }

  Future<UserProfile> getUserProfileWithStats(String userName) async {
    final cleaned = _cleanUsername(userName);
    final data = await _graphql.query(
      UserQueries.userProfileWithStatsQuery,
      variables: {'name': cleaned},
      cacheTtl: const Duration(minutes: 5),
    );
    final userJson = data['User'];
    if (userJson is! Map<String, dynamic>) {
      throw AniListException(AniListErrorCode.userNotFound, detail: cleaned);
    }
    return UserProfile.fromJson(userJson);
  }

  Future<List<SocialUserSummary>> getFollowingUsers(
    int userId, {
    bool forceRefresh = false,
  }) async {
    const maxPages = 10;
    final seenIds = <int>{};
    final result = <SocialUserSummary>[];

    for (var page = 1; page <= maxPages; page++) {
      final data = await _graphql.query(
        UserQueries.followingUsersQuery,
        variables: {'userId': userId, 'page': page, 'perPage': 50},
        cacheTtl: const Duration(minutes: 5),
        forceRefresh: forceRefresh,
      );
      final usersPage = SocialUserSummary.pageFromJson(
        data['Page'],
        field: 'following',
        page: page,
      );
      for (final user in usersPage.items) {
        if (user.id != userId && seenIds.add(user.id)) result.add(user);
      }
      if (!usersPage.hasNextPage) break;
    }

    return result;
  }

  /// What the first page of [getFollowingUsers] answered last, maybe in an
  /// earlier launch; null when nothing is saved.
  Future<List<SocialUserSummary>?> savedFollowingUsers(int userId) async {
    final data = await _graphql.readSaved(
      UserQueries.followingUsersQuery,
      variables: {'userId': userId, 'page': 1, 'perPage': 50},
    );
    if (data == null) return null;
    final page = SocialUserSummary.pageFromJson(
      data['Page'],
      field: 'following',
      page: 1,
    );
    return [
      for (final user in page.items)
        if (user.id != userId) user,
    ];
  }

  Future<List<SocialUserSummary>> searchUsers(String query) async {
    final cleaned = _cleanUsername(query);
    if (cleaned.isEmpty) return const [];
    final data = await _graphql.query(
      UserQueries.searchUsersQuery,
      variables: {'search': cleaned, 'page': 1, 'perPage': 20},
      cacheTtl: const Duration(minutes: 2),
    );
    return SocialUserSummary.pageFromJson(
      data['Page'],
      field: 'users',
      page: 1,
    ).items;
  }

  /// The profile without its social part: 1 rate-limit point instead of the
  /// 4 of [getFullUserProfile], which reuses this answer while cached.
  Future<UserProfile> getUserProfile(String userName) async =>
      UserProfile.fromJson(await _fetchProfileUser(userName));

  Future<Map<String, dynamic>> _fetchProfileUser(
    String userName, {
    bool forceRefresh = false,
  }) async {
    final cleaned = _cleanUsername(userName);
    final Map<String, dynamic> data;
    try {
      data = await _graphql.query(
        UserQueries.userFullProfileQuery,
        variables: {'name': cleaned},
        cacheTtl: const Duration(minutes: 4),
        forceRefresh: forceRefresh,
      );
    } on AniListException catch (e) {
      // AniList answers a name nobody has with a bare 404.
      if (e.statusCode != 404) rethrow;
      throw AniListException(AniListErrorCode.userNotFound, detail: cleaned);
    }
    final userJson = _accountOptions.visible(data)['User'];
    if (userJson is! Map<String, dynamic>) {
      throw AniListException(AniListErrorCode.userNotFound, detail: cleaned);
    }
    return userJson;
  }

  Future<FullUserProfileData> getFullUserProfile(
    String userName, {
    bool forceRefresh = false,
  }) async {
    final userJson = await _fetchProfileUser(
      userName,
      forceRefresh: forceRefresh,
    );
    final socialData = await _graphql.query(
      UserQueries.userSocialOverviewQuery,
      variables: _socialVariables(userJson.integer('id')),
      cacheTtl: const Duration(minutes: 2),
      forceRefresh: forceRefresh,
    );
    return FullUserProfileData.fromJson(
      userJson,
      _accountOptions.visible(socialData),
    );
  }

  /// What [getUserProfile] answered last, maybe in an earlier launch; null
  /// when nothing is saved.
  Future<UserProfile?> savedUserProfile(String userName) async {
    final userJson = await _savedProfileUser(userName);
    return userJson == null ? null : UserProfile.fromJson(userJson);
  }

  Future<Map<String, dynamic>?> _savedProfileUser(String userName) async {
    final data = await _graphql.readSaved(
      UserQueries.userFullProfileQuery,
      variables: {'name': _cleanUsername(userName)},
    );
    if (data == null) return null;
    final userJson = _accountOptions.visible(data)['User'];
    return userJson is Map<String, dynamic> ? userJson : null;
  }

  /// What [getFullUserProfile] answered last for the account [userId], maybe
  /// in an earlier launch; null when nothing is saved.
  Future<FullUserProfileData?> savedFullUserProfile(
    String userName,
    int userId,
  ) async {
    final saved = await Future.wait([
      _savedProfileUser(userName),
      _graphql.readSaved(
        UserQueries.userSocialOverviewQuery,
        variables: _socialVariables(userId),
      ),
    ]);
    final userJson = saved[0];
    final socialData = saved[1];
    return userJson == null || socialData == null
        ? null
        : FullUserProfileData.fromJson(
            userJson,
            _accountOptions.visible(socialData),
          );
  }

  static Map<String, dynamic> _socialVariables(int userId) => {
    'userId': userId,
    'perPage': 25,
  };

  Future<bool> toggleFollow(int userId) async {
    final data = await _graphql.query(
      UserQueries.toggleFollowMutation,
      variables: {'userId': userId},
    );
    _graphql.invalidateCache();
    final raw = data['ToggleFollow'];
    if (raw is! Map<String, dynamic>) {
      throw const AniListException(AniListErrorCode.followFailed);
    }
    final isFollowing = raw.flag('isFollowing');
    announce(FollowChanged(userId, isFollowing: isFollowing));
    return isFollowing;
  }

  Future<List<FollowingMediaGroup>> getFollowingCurrentMedia({
    int? excludeUserId,
    String? excludeUsername,
    bool forceRefresh = false,
  }) async {
    Future<Map<String, dynamic>> read(int page, {bool optional = false}) =>
        _graphql.query(
          UserQueries.followingCurrentMediaQuery,
          variables: _currentMediaVariables(page),
          cacheTtl: const Duration(minutes: 2),
          forceRefresh: forceRefresh,
          optional: optional,
        );
    final entries = _parseMediaList(await read(1));
    if (_crowdsOutFriends(entries, excludeUserId, excludeUsername)) {
      try {
        entries.addAll(_parseMediaList(await read(2, optional: true)));
      } on AniListException {
        // The first page is enough to show the row.
      }
    }
    return _groupCurrentMedia(entries, excludeUserId, excludeUsername);
  }

  static const int _currentMediaPerPage = 50;

  static Map<String, dynamic> _currentMediaVariables(int page) => {
    'page': page,
    'perPage': _currentMediaPerPage,
  };

  /// AniList counts the viewer among who they follow and can't leave them
  /// out: whether their own entries fill enough of a full first page to read
  /// a second one (1 more point).
  bool _crowdsOutFriends(
    List<FollowingMediaEntry> entries,
    int? viewerId,
    String? viewerName,
  ) =>
      entries.length >= _currentMediaPerPage &&
      entries
              .where(
                (entry) => entry.user.isUser(id: viewerId, name: viewerName),
              )
              .length >=
          10;

  /// What [getFollowingCurrentMedia] answered last, maybe in an earlier
  /// launch; null when nothing is saved.
  Future<List<FollowingMediaGroup>?> savedFollowingCurrentMedia({
    int? excludeUserId,
    String? excludeUsername,
  }) async {
    Future<Map<String, dynamic>?> read(int page) => _graphql.readSaved(
      UserQueries.followingCurrentMediaQuery,
      variables: _currentMediaVariables(page),
    );
    final (first, second) = await (read(1), read(2)).wait;
    if (first == null) return null;
    final entries = _parseMediaList(first);
    if (second != null &&
        _crowdsOutFriends(entries, excludeUserId, excludeUsername)) {
      entries.addAll(_parseMediaList(second));
    }
    return _groupCurrentMedia(entries, excludeUserId, excludeUsername);
  }

  /// Adult titles are left out here and not in the answer: how full its
  /// page came decides whether a second one is read.
  List<FollowingMediaGroup> _groupCurrentMedia(
    List<FollowingMediaEntry> entries,
    int? viewerId,
    String? viewerName,
  ) => FollowingMediaGroup.groupFromEntries(
    _accountOptions.showsAdult
        ? entries
        : entries.where((e) => e.media?.isAdult != true).toList(),
    viewerUserId: viewerId,
    viewerUsername: viewerName,
  );

  static List<FollowingMediaEntry> _parseMediaList(Map<String, dynamic> data) =>
      data
          .object('Page')
          .objects('mediaList')
          .map(FollowingMediaEntry.fromJson)
          .toList();

  Future<List<FollowingMediaEntry>> getFollowingOnMedia(
    int mediaId, {
    int? excludeUserId,
    String? excludeUsername,
    bool forceRefresh = false,
  }) async {
    final data = await _graphql.query(
      UserQueries.followingOnMediaQuery,
      variables: {'mediaId': mediaId, 'page': 1, 'perPage': 30},
      cacheTtl: const Duration(minutes: 3),
      forceRefresh: forceRefresh,
    );
    return _parseMediaList(data)
        .where((e) => !e.user.isUser(id: excludeUserId, name: excludeUsername))
        .toList();
  }

  Future<SocialUsersPage> getFollowingUsersPage(
    int userId, {
    int page = 1,
    int perPage = 30,
    bool forceRefresh = false,
  }) => _fetchConnectionsPage(
    document: UserQueries.followingUsersQuery,
    field: 'following',
    userId: userId,
    page: page,
    perPage: perPage,
    forceRefresh: forceRefresh,
  );

  Future<SocialUsersPage> getFollowerUsersPage(
    int userId, {
    int page = 1,
    int perPage = 30,
    bool forceRefresh = false,
  }) => _fetchConnectionsPage(
    document: UserQueries.followerUsersQuery,
    field: 'followers',
    userId: userId,
    page: page,
    perPage: perPage,
    forceRefresh: forceRefresh,
  );

  Future<SocialUsersPage> _fetchConnectionsPage({
    required String document,
    required String field,
    required int userId,
    required int page,
    required int perPage,
    bool forceRefresh = false,
  }) async {
    final data = await _graphql.query(
      document,
      variables: {'userId': userId, 'page': page, 'perPage': perPage},
      cacheTtl: const Duration(minutes: 3),
      forceRefresh: forceRefresh,
    );
    return SocialUserSummary.pageFromJson(
      data['Page'],
      field: field,
      page: page,
    );
  }

  Future<CharacterDetail> getCharacterDetail(int characterId) async {
    final data = await _graphql.query(
      MediaQueries.characterDetailQuery,
      variables: {'id': characterId},
      cacheTtl: const Duration(minutes: 10),
      publicData: true,
    );
    final raw = _accountOptions.visible(data)['Character'];
    if (raw is! Map<String, dynamic>) {
      throw const AniListException(AniListErrorCode.characterNotFound);
    }
    return CharacterDetail.fromJson(raw);
  }

  Future<DuoComparison> loadDuoComparison({
    required String myUsername,
    required String friendUsername,
    required MediaType mediaType,
  }) async {
    final sameUser =
        myUsername.trim().toLowerCase() == friendUsername.trim().toLowerCase();
    final meFuture = getUserProfileWithStats(myUsername);
    final myEntriesFuture = _mediaRepository.getVisibleUserList(
      userName: myUsername,
      type: mediaType,
    );
    final friendFuture = sameUser
        ? meFuture
        : getUserProfileWithStats(friendUsername);
    final friendEntriesFuture = sameUser
        ? myEntriesFuture
        : _mediaRepository.getVisibleUserList(
            userName: friendUsername,
            type: mediaType,
          );

    // Not `(…).wait`, which would wrap AniList's error in one of its own.
    final results = await Future.wait([
      meFuture,
      friendFuture,
      myEntriesFuture,
      friendEntriesFuture,
    ]);

    return DuoComparison.compute(
      me: results[0] as UserProfile,
      friend: results[1] as UserProfile,
      myEntries: results[2] as List<MediaListEntry>,
      friendEntries: results[3] as List<MediaListEntry>,
      mediaType: mediaType,
    );
  }
}
