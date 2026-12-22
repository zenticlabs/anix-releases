import 'package:anix/domain/models/anilist_page.dart';
import 'package:anix/domain/utils/json_reading.dart';

export 'package:anix/domain/models/anilist_page.dart';

/// AniList users as shown in social lists: following, followers, search.
class SocialUserSummary {
  const SocialUserSummary({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.scoreFormat = 'POINT_10_DECIMAL',
    this.isFollowing = false,
    this.animeCount,
  });

  final int id;
  final String name;
  final String? avatarUrl;
  final String scoreFormat;
  final bool isFollowing;
  final int? animeCount;

  factory SocialUserSummary.fromJson(Map<String, dynamic> json) =>
      SocialUserSummary(
        id: json.integer('id'),
        name: json.text('name').trim(),
        avatarUrl: json.pictureUrl('avatar'),
        scoreFormat: json
            .object('mediaListOptions')
            .text('scoreFormat', 'POINT_10_DECIMAL'),
        isFollowing: json.flag('isFollowing'),
        animeCount: json
            .object('statistics')
            .object('anime')
            .integerOrNull('count'),
      );

  /// A `Page` with users at [field] (`users`, `following`, `followers`).
  static SocialUsersPage pageFromJson(
    Object? json, {
    required String field,
    required int page,
  }) => AniListPage.fromJson(
    json,
    field: field,
    page: page,
    parse: (user) =>
        user.integer('id') > 0 ? SocialUserSummary.fromJson(user) : null,
  );

  /// Whether this is the user with that [id] or, when it isn't known, [name].
  bool isUser({int? id, String? name}) {
    if (id != null && id > 0 && id == this.id) return true;
    final wanted = name?.trim().toLowerCase() ?? '';
    return wanted.isNotEmpty && this.name.trim().toLowerCase() == wanted;
  }
}

typedef SocialUsersPage = AniListPage<SocialUserSummary>;
