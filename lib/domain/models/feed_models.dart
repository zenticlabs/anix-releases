import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/json_reading.dart';

export 'package:anix/domain/models/social_user.dart';
export 'package:anix/domain/models/user_profile_data.dart';

enum FeedFilter {
  all,
  lists,
  posts;

  /// AniList `ActivityType` values this filter asks for.
  List<String> get activityTypes => switch (this) {
    FeedFilter.all => const ['ANIME_LIST', 'MANGA_LIST', 'TEXT'],
    FeedFilter.lists => const ['ANIME_LIST', 'MANGA_LIST'],
    FeedFilter.posts => const ['TEXT'],
  };
}

enum FeedActivityKind { list, text }

class FollowingMediaEntry {
  const FollowingMediaEntry({
    required this.user,
    required this.status,
    required this.progress,
    required this.score,
    required this.updatedAt,
    this.media,
  });

  final SocialUserSummary user;
  final MediaListStatus status;
  final int progress;
  final double score;
  final int updatedAt;
  final Media? media;

  factory FollowingMediaEntry.fromJson(Map<String, dynamic> json) {
    final media = json.objectOrNull('media');
    return FollowingMediaEntry(
      user: SocialUserSummary.fromJson(json.object('user')),
      status: MediaListStatus.fromApi(json.textOrNull('status')),
      progress: json.integer('progress'),
      score: json.decimal('score'),
      updatedAt: json.integer('updatedAt'),
      media: media == null ? null : Media.fromJson(media),
    );
  }
}

class FollowingMediaGroup {
  const FollowingMediaGroup({
    required this.media,
    required this.entries,
    required this.latestUpdatedAt,
    this.includesViewer = false,
  });

  final Media media;
  final List<FollowingMediaEntry> entries;

  /// When a friend last updated it; the viewer's own updates don't count.
  final int latestUpdatedAt;
  final bool includesViewer;

  /// Groups [rawEntries] by `media.id`, deduplicating friends per media,
  /// tracking whether the viewer is also watching, and dropping viewer-only
  /// entries so "Acompanhando Agora" only highlights titles with friends.
  static List<FollowingMediaGroup> groupFromEntries(
    List<FollowingMediaEntry> rawEntries, {
    int? viewerUserId,
    String? viewerUsername,
  }) {
    final byMediaId = <int, _GroupAccumulator>{};
    for (final entry in rawEntries) {
      final media = entry.media;
      if (media == null || media.id <= 0) continue;
      final totalUnits = media.totalUnits;
      if (totalUnits != null &&
          totalUnits > 0 &&
          entry.progress >= totalUnits) {
        continue;
      }
      final acc = byMediaId.putIfAbsent(
        media.id,
        () => _GroupAccumulator(media),
      );
      if (entry.user.isUser(id: viewerUserId, name: viewerUsername)) {
        acc.includesViewer = true;
      } else {
        acc.addFriendEntry(entry);
      }
    }

    final groups =
        byMediaId.values
            .where((acc) => acc.entriesByUser.isNotEmpty)
            .map(
              (acc) => FollowingMediaGroup(
                media: acc.media,
                entries: acc.entriesByUser.values.toList(),
                latestUpdatedAt: acc.latestUpdatedAt,
                includesViewer: acc.includesViewer,
              ),
            )
            .toList()
          ..sort((a, b) => b.latestUpdatedAt.compareTo(a.latestUpdatedAt));
    return groups;
  }
}

class _GroupAccumulator {
  _GroupAccumulator(this.media);

  final Media media;
  final Map<int, FollowingMediaEntry> entriesByUser = {};
  int latestUpdatedAt = 0;
  bool includesViewer = false;

  void addFriendEntry(FollowingMediaEntry entry) {
    final existing = entriesByUser[entry.user.id];
    if (existing == null || entry.updatedAt > existing.updatedAt) {
      entriesByUser[entry.user.id] = entry;
    }
    if (entry.updatedAt > latestUpdatedAt) {
      latestUpdatedAt = entry.updatedAt;
    }
  }
}

class FeedActivityItem {
  const FeedActivityItem({
    required this.id,
    required this.kind,
    required this.user,
    required this.createdAt,
    required this.likeCount,
    required this.isLiked,
    this.isSubscribed = false,
    required this.replyCount,
    this.statusText = '',
    this.progressText,
    this.media,
    this.text = '',
  });

  final int id;
  final FeedActivityKind kind;
  final SocialUserSummary user;
  final int createdAt;
  final int likeCount;
  final bool isLiked;
  final bool isSubscribed;
  final int replyCount;
  final String statusText;
  final String? progressText;
  final Media? media;

  /// As AniList's HTML.
  final String text;

  DateTime get createdDate => DateTime.fromMillisecondsSinceEpoch(
    createdAt * 1000,
    isUtc: true,
  ).toLocal();

  /// What a list activity did, with its episode/chapter range ("37–38"); null
  /// for text posts or missing media. Views write it with `listActivityPrefix`.
  ListActivityAction? get action {
    final targetMedia = media;
    if (targetMedia == null) return null;
    final progress = progressText?.trim() ?? '';
    return (
      kind: classifyListActivity(statusText, targetMedia.type),
      range: progress.isEmpty
          ? null
          : progress.replaceAll(RegExp(r'\s*-\s*'), '–'),
    );
  }

  FeedActivityItem copyWith({
    int? likeCount,
    bool? isLiked,
    bool? isSubscribed,
    int? replyCount,
  }) {
    return FeedActivityItem(
      id: id,
      kind: kind,
      user: user,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      isSubscribed: isSubscribed ?? this.isSubscribed,
      replyCount: replyCount ?? this.replyCount,
      statusText: statusText,
      progressText: progressText,
      media: media,
      text: text,
    );
  }

  /// The order of every list of activities.
  static int newestFirst(FeedActivityItem a, FeedActivityItem b) {
    final byTime = b.createdAt.compareTo(a.createdAt);
    return byTime != 0 ? byTime : b.id.compareTo(a.id);
  }

  /// The activity as it looks once the like is toggled.
  FeedActivityItem withLikeToggled() => copyWith(
    isLiked: !isLiked,
    likeCount: math.max(0, likeCount + (isLiked ? -1 : 1)),
  );

  /// Null for an activity without its author, title or text.
  static FeedActivityItem? fromJson(Map<String, dynamic> json) {
    final user = json.objectOrNull('user');
    final media = json.objectOrNull('media');
    final isText = json['__typename'] == 'TextActivity';
    final text = isText ? json.text('text') : '';
    if (user == null || (isText ? text.trim().isEmpty : media == null)) {
      return null;
    }
    return FeedActivityItem(
      id: json.integer('id'),
      kind: isText ? FeedActivityKind.text : FeedActivityKind.list,
      user: SocialUserSummary.fromJson(user),
      createdAt: json.integer('createdAt'),
      likeCount: json.integer('likeCount'),
      isLiked: json.flag('isLiked'),
      isSubscribed: json.flag('isSubscribed'),
      replyCount: json.integer('replyCount'),
      statusText: isText ? '' : json.text('status'),
      progressText: isText ? null : json.textOrNull('progress'),
      media: isText ? null : Media.fromJson(media!),
      text: text,
    );
  }

  static FeedActivitiesPage pageFromJson(Object? json, {required int page}) =>
      AniListPage.fromJson(
        json,
        field: 'activities',
        page: page,
        parse: fromJson,
      );
}

typedef FeedActivitiesPage = AniListPage<FeedActivityItem>;

class ActivityReplyItem {
  const ActivityReplyItem({
    required this.id,
    required this.activityId,
    required this.user,
    required this.text,
    required this.createdAt,
    required this.likeCount,
    required this.isLiked,
  });

  final int id;
  final int activityId;
  final SocialUserSummary user;

  /// As AniList's HTML.
  final String text;
  final int createdAt;
  final int likeCount;
  final bool isLiked;

  DateTime get createdDate => DateTime.fromMillisecondsSinceEpoch(
    createdAt * 1000,
    isUtc: true,
  ).toLocal();

  ActivityReplyItem copyWith({int? likeCount, bool? isLiked}) {
    return ActivityReplyItem(
      id: id,
      activityId: activityId,
      user: user,
      text: text,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
    );
  }

  /// The reply as it looks once the like is toggled.
  ActivityReplyItem withLikeToggled() => copyWith(
    isLiked: !isLiked,
    likeCount: math.max(0, likeCount + (isLiked ? -1 : 1)),
  );

  static ActivityReplyItem? fromJson(Map<String, dynamic> json) {
    final id = json.integer('id');
    if (id <= 0) return null;
    return ActivityReplyItem(
      id: id,
      activityId: json.integer('activityId'),
      user: SocialUserSummary.fromJson(json.object('user')),
      text: json.text('text'),
      createdAt: json.integer('createdAt'),
      likeCount: json.integer('likeCount'),
      isLiked: json.flag('isLiked'),
    );
  }
}

typedef ActivityRepliesPage = AniListPage<ActivityReplyItem>;
