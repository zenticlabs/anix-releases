import 'dart:async';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/person_detail.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/domain/models/suggested_person.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/review_text.dart';

class FakeUserRepository extends UserRepository {
  FakeUserRepository(MediaRepository mediaRepository)
    : super(
        graphqlService: AniListGraphqlService(),
        mediaRepository: mediaRepository,
      );

  /// Acts as a change made on another screen.
  void tell(SocialChange change) => announce(change);

  final Map<MediaType, Completer<DuoComparison>> pendingComparisons = {};
  DuoComparison? customComparison;
  FeedActivitiesPage Function(int userId, int page, FeedFilter filter)?
  userActivitiesBuilder;
  bool failNextLike = false;

  /// Who everybody follows here, and how many there would be in all.
  List<SocialUserSummary> following = const [
    SocialUserSummary(id: 10, name: 'Alice'),
    SocialUserSummary(id: 11, name: 'Bob'),
  ];
  int? followingTotal;
  List<SuggestedPerson> people = const [];
  bool failNextFollow = false;
  FeedFilter? lastFilter;

  @override
  Future<UserProfile> getUserProfile(String userName) async =>
      (await getFullUserProfile(userName)).profile;

  @override
  Future<FullUserProfileData> getFullUserProfile(
    String userName, {
    bool forceRefresh = false,
  }) async {
    return FullUserProfileData(
      profile: UserProfile(
        id: 20,
        name: userName,
        about: 'Fã de <b>scifi</b><br>e mangá',
        favouriteAnimeIds: const {99},
        favouriteCharacterIds: const {35252},
      ),
      isFollower: true,
      followersCount: 15,
      followingCount: 9,
      favourites: UserFavourites(
        anime: const [
          Media(
            id: 99,
            type: MediaType.anime,
            title: MediaTitle(userPreferred: 'Steins;Gate'),
          ),
        ],
        characters: const [
          UserCharacterFavourite(id: 35252, name: 'Rintarou Okabe'),
        ],
      ),
    );
  }

  @override
  Future<UserProfile> getUserProfileWithStats(
    String userName, {
    bool forceRefresh = false,
  }) async {
    return UserProfile.fromJson({
      'id': 1,
      'name': userName,
      'favourites': {
        'anime': {
          'nodes': [
            {'id': 99},
          ],
        },
        'manga': {'nodes': []},
        'characters': {
          'nodes': [
            {'id': 35252},
          ],
        },
      },
    });
  }

  @override
  Future<SocialUsersPage> getFollowerUsersPage(
    int userId, {
    int page = 1,
    int perPage = 30,
    bool forceRefresh = false,
  }) async {
    return SocialUsersPage(
      items: const [SocialUserSummary(id: 77, name: 'Kurisu')],
      hasNextPage: false,
      currentPage: page,
    );
  }

  @override
  Future<SocialUsersPage> getFollowingUsersPage(
    int userId, {
    int page = 1,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    return SocialUsersPage(
      items: following,
      total: followingTotal,
      hasNextPage: false,
      currentPage: page,
    );
  }

  @override
  Future<CharacterDetail> getCharacterDetail(int characterId) async {
    return const CharacterDetail(
      id: 35252,
      name: 'Rintarou Okabe',
      nativeName: '岡部倫太郎',
      favourites: 12345,
      about: [
        ReviewBlock(ReviewBlockKind.paragraph, [
          ReviewSpan('Cientista louco '),
          ReviewSpan('Hououin Kyouma', italic: true),
          ReviewSpan('.'),
        ]),
      ],
      siteUrl: 'https://anilist.co/character/35252',
    );
  }

  @override
  Future<bool> toggleFollow(int userId) async {
    if (failNextFollow) {
      failNextFollow = false;
      throw const AniListException(AniListErrorCode.followFailed);
    }
    return true;
  }

  @override
  Future<int> getUserIdByName(String userName) async => 1;

  @override
  Future<List<SuggestedPerson>> getPeopleOnTitles(
    List<int> mediaIds, {
    required int viewerId,
  }) async => people;

  @override
  Future<List<FollowingMediaGroup>> getFollowingCurrentMedia({
    int? excludeUserId,
    String? excludeUsername,
    bool forceRefresh = false,
  }) async => const [
    FollowingMediaGroup(
      media: Media(
        id: 50,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Frieren'),
        episodes: 28,
      ),
      entries: [
        FollowingMediaEntry(
          id: 1,
          user: SocialUserSummary(id: 10, name: 'Alice'),
          status: MediaListStatus.current,
          progress: 12,
          score: 9,
          updatedAt: 200,
        ),
      ],
      latestUpdatedAt: 200,
    ),
  ];

  @override
  Future<FeedActivitiesPage> getFollowingActivities({
    int page = 1,
    int perPage = 25,
    FeedFilter filter = FeedFilter.all,
    int? excludeUserId,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    lastFilter = filter;
    return FeedActivitiesPage(
      items: [
        FeedActivityItem(
          id: 700 + filter.index,
          kind: filter == FeedFilter.posts
              ? FeedActivityKind.text
              : FeedActivityKind.list,
          user: const SocialUserSummary(id: 10, name: 'Alice'),
          createdAt: 1000,
          likeCount: 3,
          isLiked: false,
          replyCount: 1,
          statusText: 'watched episode',
          progressText: '12',
          text: filter == FeedFilter.posts ? 'Bom episódio!' : '',
        ),
      ],
      hasNextPage: false,
      currentPage: page,
    );
  }

  @override
  Future<({int id, bool isLiked, int likeCount})> toggleActivityLike(
    int activityId,
  ) async {
    if (failNextLike) {
      failNextLike = false;
      throw const AniListException(AniListErrorCode.likeActivityFailed);
    }
    return (id: activityId, isLiked: true, likeCount: 4);
  }

  @override
  Future<FeedActivitiesPage> getUserFeedActivities(
    int userId, {
    int page = 1,
    int perPage = 25,
    FeedFilter filter = FeedFilter.all,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    if (userActivitiesBuilder != null) {
      return userActivitiesBuilder!(userId, page, filter);
    }
    return FeedActivitiesPage(
      items: const [],
      hasNextPage: false,
      currentPage: page,
    );
  }

  @override
  Future<DuoComparison> loadDuoComparison({
    required String myUsername,
    required String friendUsername,
    required MediaType mediaType,
  }) {
    final completer = pendingComparisons[mediaType];
    if (completer != null) return completer.future;
    if (customComparison != null) {
      return Future.value(customComparison!);
    }
    return Future.value(
      const DuoComparison(
        me: UserProfile(id: 1, name: 'Me'),
        friend: UserProfile(id: 2, name: 'Friend'),
        shared: [],
        onlyMe: [],
        onlyFriend: [],
        compatibilityPercent: 80,
      ),
    );
  }
}

class RaceFakeUserRepository extends UserRepository {
  RaceFakeUserRepository(MediaRepository mediaRepository)
    : super(
        graphqlService: AniListGraphqlService(),
        mediaRepository: mediaRepository,
      );

  Completer<FeedActivitiesPage>? feedPageCompleter;
  bool failNextUserActivities = false;

  @override
  Future<UserProfile> getUserProfile(String userName) async =>
      (await getFullUserProfile(userName)).profile;

  @override
  Future<FullUserProfileData> getFullUserProfile(
    String userName, {
    bool forceRefresh = false,
  }) async {
    return FullUserProfileData(
      profile: const UserProfile(id: 1, name: 'Neko'),
      favourites: const UserFavourites(
        anime: [
          Media(
            id: 50,
            type: MediaType.anime,
            title: MediaTitle(userPreferred: 'Frieren'),
          ),
        ],
      ),
      activities: const [
        FeedActivityItem(
          id: 10,
          kind: FeedActivityKind.text,
          user: SocialUserSummary(id: 1, name: 'Neko'),
          createdAt: 100,
          likeCount: 0,
          isLiked: false,
          replyCount: 0,
          text: 'hi',
        ),
      ],
      activitiesHasNextPage: true,
    );
  }

  @override
  Future<FeedActivitiesPage> getUserFeedActivities(
    int userId, {
    int page = 1,
    int perPage = 25,
    FeedFilter filter = FeedFilter.all,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    if (failNextUserActivities) {
      failNextUserActivities = false;
      throw const AniListException(AniListErrorCode.requestFailed);
    }
    if (page > 1 && feedPageCompleter != null) {
      return feedPageCompleter!.future;
    }
    return const FeedActivitiesPage(
      items: [],
      hasNextPage: false,
      currentPage: 1,
    );
  }

  @override
  Future<int> getUserIdByName(String userName) async => 1;

  @override
  Future<SocialUsersPage> getFollowingUsersPage(
    int userId, {
    int page = 1,
    bool forceRefresh = false,
    bool optional = false,
  }) async => const SocialUsersPage(
    items: [SocialUserSummary(id: 2, name: 'Friend')],
    hasNextPage: false,
    currentPage: 1,
  );

  @override
  Future<List<FollowingMediaGroup>> getFollowingCurrentMedia({
    int? excludeUserId,
    String? excludeUsername,
    bool forceRefresh = false,
  }) async => const [];

  @override
  Future<FeedActivitiesPage> getFollowingActivities({
    int page = 1,
    int perPage = 25,
    FeedFilter filter = FeedFilter.all,
    int? excludeUserId,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    if (page > 1 && feedPageCompleter != null) {
      return feedPageCompleter!.future;
    }
    return const FeedActivitiesPage(
      items: [
        FeedActivityItem(
          id: 1,
          kind: FeedActivityKind.text,
          user: SocialUserSummary(id: 2, name: 'Friend'),
          createdAt: 200,
          likeCount: 0,
          isLiked: false,
          replyCount: 0,
          text: 'fresh',
        ),
      ],
      hasNextPage: true,
      currentPage: 1,
    );
  }

  @override
  Future<ActivityRepliesPage> getActivityReplies(
    int activityId, {
    int page = 1,
    int perPage = 25,
    bool forceRefresh = false,
  }) async =>
      const ActivityRepliesPage(items: [], hasNextPage: false, currentPage: 1);

  @override
  Future<ActivityReplyItem> postActivityReply(
    int activityId, {
    required String text,
  }) async {
    throw const AniListException(AniListErrorCode.replyPostFailed);
  }

  @override
  Future<List<FollowingMediaEntry>> getFollowingOnMedia(
    int mediaId, {
    int? excludeUserId,
    String? excludeUsername,
    bool forceRefresh = false,
  }) async => const [];
}

/// Minimal profile + zero unread notifications, no network.
class StubProfileUserRepository extends UserRepository {
  StubProfileUserRepository(
    AniListGraphqlService gql,
    MediaRepository mediaRepo,
  ) : super(graphqlService: gql, mediaRepository: mediaRepo);

  @override
  Future<UserProfile> getUserProfile(String userName) async =>
      (await getFullUserProfile(userName)).profile;

  @override
  Future<FullUserProfileData> getFullUserProfile(
    String userName, {
    bool forceRefresh = false,
  }) async => FullUserProfileData(profile: UserProfile(id: 1, name: userName));
}

/// The profile a notifications screen test needs, no network.
class FakeNotificationsUserRepository extends UserRepository {
  FakeNotificationsUserRepository()
    : super(
        graphqlService: AniListGraphqlService(),
        mediaRepository: MediaRepository(
          graphqlService: AniListGraphqlService(),
        ),
      );

  @override
  Future<UserProfile> getUserProfileWithStats(
    String userName, {
    bool forceRefresh = false,
  }) async => const UserProfile(id: 7, name: 'animefan');
}
