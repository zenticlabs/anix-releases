import 'dart:async';

import 'package:anix/data/repositories/activity_methods.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/social_change.dart';

import 'fake_media_repository.dart';
import 'fake_user_repository.dart';

/// Lets a test choose the order AniList's answers arrive in: each call waits
/// until its completer is completed. Announces what was accepted, as the real
/// repository does.
class HeldUserRepository extends FakeUserRepository {
  HeldUserRepository() : super(FakeMediaRepository());

  final like = Completer<LikeToggle>();
  final subscription = Completer<bool>();
  final deletion = Completer<void>();
  final post = Completer<ActivityReplyItem>();

  /// The answers to come, first to last; none left: [activities] at once.
  final feedAnswers = <Completer<FeedActivitiesPage>>[];
  final replyAnswers = <Completer<ActivityRepliesPage>>[];

  List<FeedActivityItem> activities = [item(3), item(2), item(1)];

  static FeedActivityItem item(int id, {int replyCount = 0}) =>
      FeedActivityItem(
        id: id,
        kind: FeedActivityKind.text,
        user: const SocialUserSummary(id: 1, name: 'TestUser'),
        createdAt: id,
        likeCount: 0,
        isLiked: false,
        replyCount: replyCount,
        text: 'post $id',
      );

  FeedActivitiesPage page(List<FeedActivityItem> items) =>
      FeedActivitiesPage(items: items, hasNextPage: false, currentPage: 1);

  @override
  Future<FeedActivitiesPage> getFollowingActivities({
    int page = 1,
    int perPage = 25,
    FeedFilter filter = FeedFilter.all,
    int? excludeUserId,
    bool forceRefresh = false,
    bool optional = false,
  }) async => feedAnswers.isEmpty
      ? this.page(activities)
      : await feedAnswers.removeAt(0).future;

  @override
  Future<FullUserProfileData> getFullUserProfile(
    String userName, {
    bool forceRefresh = false,
  }) async => (await super.getFullUserProfile(
    userName,
  )).copyWith(activities: activities);

  @override
  Future<LikeToggle> toggleActivityLike(int activityId) async {
    final answer = await like.future;
    announce(
      ActivityChanged(
        activityId,
        isLiked: answer.isLiked,
        likeCount: answer.likeCount,
      ),
    );
    return answer;
  }

  @override
  Future<bool> toggleActivitySubscription(
    int activityId, {
    required bool subscribe,
  }) async {
    final answer = await subscription.future;
    announce(ActivityChanged(activityId, isSubscribed: answer));
    return answer;
  }

  @override
  Future<void> deleteActivity(int activityId) async {
    await deletion.future;
    announce(ActivityDeleted(activityId));
  }

  @override
  Future<FeedActivityItem> postTextActivity({required String text}) async {
    final created = item(9);
    announce(ActivityPosted(created));
    return created;
  }

  @override
  Future<ActivityRepliesPage> getActivityReplies(
    int activityId, {
    int page = 1,
    int perPage = 30,
    bool forceRefresh = false,
  }) => replyAnswers.removeAt(0).future;

  @override
  Future<ActivityReplyItem> postActivityReply(
    int activityId, {
    required String text,
  }) => post.future;
}
