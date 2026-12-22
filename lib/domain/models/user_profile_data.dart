import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/anilist_text_cleaner.dart';
import 'package:anix/domain/utils/json_reading.dart';
import 'package:anix/domain/utils/person_name.dart';

/// A user's full profile page: favourites, characters, staff and studios.
class UserCharacterFavourite {
  const UserCharacterFavourite({
    required this.id,
    required this.name,
    this.imageUrl,
    this.siteUrl,
  });

  final int id;
  final String name;
  final String? imageUrl;
  final String? siteUrl;

  factory UserCharacterFavourite.fromJson(Map<String, dynamic> json) =>
      UserCharacterFavourite(
        id: json.integer('id'),
        name: preferredName(json['name']),
        imageUrl: json.pictureUrl('image'),
        siteUrl: json.textOrNull('siteUrl'),
      );
}

class CharacterDetail {
  const CharacterDetail({
    required this.id,
    required this.name,
    this.nativeName,
    this.imageUrl,
    this.description,
    this.favourites = 0,
    this.siteUrl,
    this.media = const [],
  });

  final int id;
  final String name;
  final String? nativeName;
  final String? imageUrl;
  final String? description;
  final int favourites;
  final String? siteUrl;
  final List<Media> media;

  String get cleanDescription {
    final raw = description;
    if (raw == null || raw.trim().isEmpty) return '';
    return cleanAniListMarkup(raw);
  }

  factory CharacterDetail.fromJson(Map<String, dynamic> json) =>
      CharacterDetail(
        id: json.integer('id'),
        name: preferredName(json['name']),
        nativeName: json.object('name').textOrNull('native')?.trim(),
        imageUrl: json.pictureUrl('image'),
        description: json.textOrNull('description'),
        favourites: json.integer('favourites'),
        siteUrl: json.textOrNull('siteUrl'),
        media: json
            .object('media')
            .objects('nodes')
            .map(Media.fromJson)
            .toList(),
      );
}

class UserStaffFavourite {
  const UserStaffFavourite({
    required this.id,
    required this.name,
    this.imageUrl,
    this.siteUrl,
  });

  final int id;
  final String name;
  final String? imageUrl;
  final String? siteUrl;

  factory UserStaffFavourite.fromJson(Map<String, dynamic> json) =>
      UserStaffFavourite(
        id: json.integer('id'),
        name: preferredName(json['name']),
        imageUrl: json.pictureUrl('image'),
        siteUrl: json.textOrNull('siteUrl'),
      );
}

class UserStudioFavourite {
  const UserStudioFavourite({
    required this.id,
    required this.name,
    this.siteUrl,
    this.isAnimationStudio = true,
  });

  final int id;
  final String name;
  final String? siteUrl;
  final bool isAnimationStudio;

  factory UserStudioFavourite.fromJson(Map<String, dynamic> json) =>
      UserStudioFavourite(
        id: json.integer('id'),
        name: json.text('name').trim(),
        siteUrl: json.textOrNull('siteUrl'),
        isAnimationStudio: json.flag('isAnimationStudio', fallback: true),
      );
}

class UserFavourites {
  const UserFavourites({
    this.anime = const [],
    this.manga = const [],
    this.characters = const [],
    this.staff = const [],
    this.studios = const [],
  });

  final List<Media> anime;
  final List<Media> manga;
  final List<UserCharacterFavourite> characters;
  final List<UserStaffFavourite> staff;
  final List<UserStudioFavourite> studios;

  bool get isEmpty =>
      anime.isEmpty &&
      manga.isEmpty &&
      characters.isEmpty &&
      staff.isEmpty &&
      studios.isEmpty;

  UserFavourites withFavourite(Media media, {required bool favourite}) {
    List<Media> edited(List<Media> titles, MediaType type) => media.type != type
        ? titles
        : [
            ...titles.where((title) => title.id != media.id),
            if (favourite) media,
          ];

    return UserFavourites(
      anime: edited(anime, MediaType.anime),
      manga: edited(manga, MediaType.manga),
      characters: characters,
      staff: staff,
      studios: studios,
    );
  }

  factory UserFavourites.fromJson(Map<String, dynamic> json) {
    List<T> nodes<T>(String key, T Function(Map<String, dynamic> json) parse) =>
        [
          for (final node in json.object(key).objects('nodes'))
            if (node.integer('id') > 0) parse(node),
        ];

    return UserFavourites(
      anime: nodes('anime', Media.fromJson),
      manga: nodes('manga', Media.fromJson),
      characters: nodes('characters', UserCharacterFavourite.fromJson),
      staff: nodes('staff', UserStaffFavourite.fromJson),
      studios: nodes('studios', UserStudioFavourite.fromJson),
    );
  }
}

class FullUserProfileData {
  const FullUserProfileData({
    required this.profile,
    this.isFollowing = false,
    this.isFollower = false,
    this.isBlocked = false,
    this.donatorBadge,
    this.createdAt,
    this.siteUrl,
    this.followersCount = 0,
    this.followingCount = 0,
    this.favourites = const UserFavourites(),
    this.activities = const [],
    this.activitiesHasNextPage = false,
  });

  /// Builds the profile from AniList's `User` ([userJson]) and the social
  /// overview query's data ([socialJson]: follower counts, first activities).
  factory FullUserProfileData.fromJson(
    Map<String, dynamic> userJson,
    Map<String, dynamic> socialJson,
  ) {
    int totalOf(String key) =>
        socialJson.object(key).object('pageInfo').integer('total');

    final activities = FeedActivityItem.pageFromJson(
      socialJson['activitiesPage'],
      page: 1,
    );
    final badge = userJson.text('donatorBadge').trim();
    return FullUserProfileData(
      profile: UserProfile.fromJson(userJson),
      isFollowing: userJson.flag('isFollowing'),
      isFollower: userJson.flag('isFollower'),
      isBlocked: userJson.flag('isBlocked'),
      donatorBadge: userJson.integer('donatorTier') > 0 && badge.isNotEmpty
          ? badge
          : null,
      createdAt: userJson.integerOrNull('createdAt'),
      siteUrl: userJson.textOrNull('siteUrl'),
      followersCount: totalOf('followersPage'),
      followingCount: totalOf('followingPage'),
      favourites: UserFavourites.fromJson(userJson.object('favourites')),
      activities: activities.items,
      activitiesHasNextPage: activities.hasNextPage,
    );
  }

  final UserProfile profile;
  final bool isFollowing;
  final bool isFollower;

  /// Whether the viewer blocked them, on AniList's site.
  final bool isBlocked;
  final String? donatorBadge;
  final int? createdAt;
  final String? siteUrl;
  final int followersCount;
  final int followingCount;
  final UserFavourites favourites;
  final List<FeedActivityItem> activities;
  final bool activitiesHasNextPage;

  String get cleanAbout {
    final raw = profile.about;
    if (raw == null || raw.trim().isEmpty) return '';
    return cleanAniListMarkup(raw);
  }

  DateTime? get createdDate => createdAt != null && createdAt! > 0
      ? DateTime.fromMillisecondsSinceEpoch(
          createdAt! * 1000,
          isUtc: true,
        ).toLocal()
      : null;

  FullUserProfileData copyWith({
    UserProfile? profile,
    UserFavourites? favourites,
    bool? isFollowing,
    int? followersCount,
    int? followingCount,
    List<FeedActivityItem>? activities,
    bool? activitiesHasNextPage,
  }) {
    return FullUserProfileData(
      profile: profile ?? this.profile,
      isFollowing: isFollowing ?? this.isFollowing,
      isFollower: isFollower,
      isBlocked: isBlocked,
      donatorBadge: donatorBadge,
      createdAt: createdAt,
      siteUrl: siteUrl,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      favourites: favourites ?? this.favourites,
      activities: activities ?? this.activities,
      activitiesHasNextPage:
          activitiesHasNextPage ?? this.activitiesHasNextPage,
    );
  }
}
