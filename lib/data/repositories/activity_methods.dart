import 'dart:async';

import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/activity_queries.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/domain/models/suggested_person.dart';
import 'package:anix/domain/utils/json_reading.dart';
import 'package:flutter/foundation.dart';

/// The result of liking or unliking an activity or reply.
typedef LikeToggle = ({int id, bool isLiked, int likeCount});

/// The activities part of `UserRepository`: feeds, posts, likes and replies,
/// and what tells the screens about the viewer's changes.
mixin ActivityMethods {
  @protected
  AniListGraphqlService get graphql;
  @protected
  AccountOptionsRepository? get accountOptions;

  final _changes = StreamController<SocialChange>.broadcast();

  /// What the viewer changed, once AniList accepted it. Session ViewModels
  /// listen instead of being told by the screen that made the change.
  Stream<SocialChange> get changes => _changes.stream;

  @protected
  void announce(SocialChange change) => _changes.add(change);

  Future<FeedActivitiesPage> getUserFeedActivities(
    int userId, {
    int page = 1,
    int perPage = 25,
    FeedFilter filter = FeedFilter.all,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    final data = await graphql.query(
      ActivityQueries.userFeedActivitiesQuery,
      variables: {
        'userId': userId,
        'page': page,
        'perPage': perPage,
        'typeIn': filter.activityTypes,
      },
      cacheTtl: const Duration(minutes: 1),
      forceRefresh: forceRefresh,
      optional: optional,
    );
    return _activitiesPage(data, page);
  }

  /// People the viewer doesn't follow who just updated one of [mediaIds],
  /// the closest first (1 point).
  Future<List<SuggestedPerson>> getPeopleOnTitles(
    List<int> mediaIds, {
    required int viewerId,
  }) async {
    if (mediaIds.isEmpty) return const [];
    final data = await graphql.query(
      ActivityQueries.titleUpdatesQuery,
      variables: {'mediaIds': mediaIds, 'perPage': 50},
      cacheTtl: const Duration(minutes: 5),
    );
    return SuggestedPerson.fromUpdates(
      accountOptions.visible(data).object('Page').objects('activities'),
      viewerId: viewerId,
    );
  }

  FeedActivitiesPage _activitiesPage(Map<String, dynamic> data, int page) =>
      FeedActivityItem.pageFromJson(
        accountOptions.visible(data)['Page'],
        page: page,
      );

  /// One page of the activities of who the viewer follows and
  /// their own, minus [excludeUserId]'s. [optional] reads
  /// throw `rateLimited` instead of spending a slot the app may need.
  Future<FeedActivitiesPage> getFollowingActivities({
    int page = 1,
    int perPage = 50,
    FeedFilter filter = FeedFilter.all,
    int? excludeUserId,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    final data = await graphql.query(
      ActivityQueries.followingFeedActivitiesQuery,
      variables: _feedVariables(page, perPage, filter, excludeUserId),
      cacheTtl: const Duration(minutes: 1),
      forceRefresh: forceRefresh,
      optional: optional,
    );
    return _activitiesPage(data, page);
  }

  static Map<String, dynamic> _feedVariables(
    int page,
    int perPage,
    FeedFilter filter,
    int? excludeUserId,
  ) => {
    'page': page,
    'perPage': perPage,
    'typeIn': filter.activityTypes,
    'userIdNot': ?excludeUserId,
  };

  /// What the first page of [getFollowingActivities] answered last, maybe in
  /// an earlier launch; null when nothing is saved.
  Future<FeedActivitiesPage?> savedFollowingActivities() async {
    final data = await graphql.readSaved(
      ActivityQueries.followingFeedActivitiesQuery,
      variables: _feedVariables(1, 50, FeedFilter.all, null),
    );
    return data == null ? null : _activitiesPage(data, 1);
  }

  Future<FeedActivityItem> postTextActivity({required String text}) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) {
      throw const AniListException(AniListErrorCode.statusEmpty);
    }
    if (cleaned.length < 5) {
      throw const AniListException(
        AniListErrorCode.statusTooShort,
        detail: '5',
      );
    }
    final data = await graphql.query(
      ActivityQueries.saveTextActivityMutation,
      variables: {'text': cleaned},
    );
    graphql.invalidateCache();
    final raw = data['SaveTextActivity'];
    if (raw is! Map<String, dynamic>) {
      throw const AniListException(AniListErrorCode.statusPostFailed);
    }
    final item = FeedActivityItem.fromJson(raw);
    if (item == null) {
      throw const AniListException(AniListErrorCode.statusPostFailed);
    }
    announce(ActivityPosted(item));
    return item;
  }

  Future<void> deleteActivity(int activityId) async {
    await _delete(
      ActivityQueries.deleteActivityMutation,
      'DeleteActivity',
      activityId,
      AniListErrorCode.deleteActivityFailed,
    );
    announce(ActivityDeleted(activityId));
  }

  Future<LikeToggle> toggleActivityLike(int activityId) async {
    final like = await _toggleLike(
      ActivityQueries.toggleActivityLikeMutation,
      activityId,
      AniListErrorCode.likeActivityFailed,
    );
    announce(
      ActivityChanged(
        activityId,
        isLiked: like.isLiked,
        likeCount: like.likeCount,
      ),
    );
    return like;
  }

  Future<bool> toggleActivitySubscription(
    int activityId, {
    required bool subscribe,
  }) async {
    final data = await graphql.query(
      ActivityQueries.toggleActivitySubscriptionMutation,
      variables: {'activityId': activityId, 'subscribe': subscribe},
    );
    graphql.invalidateCache();
    final raw = data['ToggleActivitySubscription'];
    if (raw is! Map<String, dynamic>) {
      throw const AniListException(AniListErrorCode.subscribeFailed);
    }
    final isSubscribed = raw.flag('isSubscribed', fallback: subscribe);
    announce(ActivityChanged(activityId, isSubscribed: isSubscribed));
    return isSubscribed;
  }

  Future<ActivityRepliesPage> getActivityReplies(
    int activityId, {
    int page = 1,
    int perPage = 30,
    bool forceRefresh = false,
  }) async {
    final data = await graphql.query(
      ActivityQueries.activityRepliesQuery,
      variables: {'activityId': activityId, 'page': page, 'perPage': perPage},
      cacheTtl: const Duration(seconds: 30),
      forceRefresh: forceRefresh,
    );
    return AniListPage.fromJson(
      data['Page'],
      field: 'activityReplies',
      page: page,
      parse: ActivityReplyItem.fromJson,
    );
  }

  /// Tells the screens that list the activity how many replies it has now:
  /// only who shows the replies knows.
  void reportReplyCount(int activityId, int count) =>
      announce(ActivityChanged(activityId, replyCount: count));

  Future<ActivityReplyItem> postActivityReply(
    int activityId, {
    required String text,
  }) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) {
      throw const AniListException(AniListErrorCode.replyEmpty);
    }
    final data = await graphql.query(
      ActivityQueries.saveActivityReplyMutation,
      variables: {'activityId': activityId, 'text': cleaned},
    );
    graphql.invalidateCache();
    final raw = data['SaveActivityReply'];
    if (raw is! Map<String, dynamic>) {
      throw const AniListException(AniListErrorCode.replyPostFailed);
    }
    final reply = ActivityReplyItem.fromJson(raw);
    if (reply == null) {
      throw const AniListException(AniListErrorCode.replyPostFailed);
    }
    return reply;
  }

  Future<void> deleteActivityReply(int replyId) => _delete(
    ActivityQueries.deleteActivityReplyMutation,
    'DeleteActivityReply',
    replyId,
    AniListErrorCode.deleteReplyFailed,
  );

  Future<LikeToggle> toggleActivityReplyLike(int replyId) => _toggleLike(
    ActivityQueries.toggleActivityReplyLikeMutation,
    replyId,
    AniListErrorCode.likeReplyFailed,
  );

  Future<LikeToggle> _toggleLike(
    String mutation,
    int id,
    AniListErrorCode failure,
  ) async {
    final data = await graphql.query(mutation, variables: {'id': id});
    graphql.invalidateCache();
    final raw = data['ToggleLikeV2'];
    if (raw is! Map<String, dynamic>) throw AniListException(failure);
    return (
      id: raw.integer('id', id),
      isLiked: raw.flag('isLiked'),
      likeCount: raw.integer('likeCount'),
    );
  }

  Future<void> _delete(
    String mutation,
    String field,
    int id,
    AniListErrorCode failure,
  ) async {
    final data = await graphql.query(mutation, variables: {'id': id});
    graphql.invalidateCache();
    final raw = data[field];
    if (raw is! Map<String, dynamic> || raw['deleted'] != true) {
      throw AniListException(failure);
    }
  }
}
