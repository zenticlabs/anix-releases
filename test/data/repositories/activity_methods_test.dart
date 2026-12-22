import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/activity_queries.dart';
import 'package:anix/data/services/queries/user_queries.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers the viewer's social mutations; [refuses] makes AniList say no.
class _SocialGraphql extends AniListGraphqlService {
  bool refuses = false;

  @override
  Future<Map<String, dynamic>> query(
    String document, {
    Map<String, dynamic> variables = const {},
    String? accessToken,
    Duration? cacheTtl,
    bool forceRefresh = false,
    bool optional = false,
    bool publicData = false,
    Duration maxWait = AniListGraphqlService.maxRateLimitWait,
  }) async => refuses
      ? const {}
      : switch (document) {
          ActivityQueries.toggleActivityLikeMutation => {
            'ToggleLikeV2': {'id': 5, 'isLiked': true, 'likeCount': 3},
          },
          ActivityQueries.toggleActivitySubscriptionMutation => {
            'ToggleActivitySubscription': {'id': 5, 'isSubscribed': true},
          },
          ActivityQueries.deleteActivityMutation => {
            'DeleteActivity': {'deleted': true},
          },
          ActivityQueries.saveTextActivityMutation => {
            'SaveTextActivity': {
              '__typename': 'TextActivity',
              'id': 6,
              'text': variables['text'],
              'user': {'id': 1, 'name': 'animefan'},
            },
          },
          UserQueries.toggleFollowMutation => {
            'ToggleFollow': {'id': 9, 'isFollowing': true},
          },
          _ => const {},
        };
}

void main() {
  test('tells what the viewer changed, only once AniList accepts it', () async {
    final graphql = _SocialGraphql();
    addTearDown(graphql.close);
    final repo = UserRepository(
      graphqlService: graphql,
      mediaRepository: MediaRepository(graphqlService: graphql),
    );
    final told = <SocialChange>[];
    repo.changes.listen(told.add);
    final actions = [
      () => repo.toggleActivityLike(5),
      () => repo.toggleActivitySubscription(5, subscribe: true),
      () => repo.deleteActivity(5),
      () => repo.postTextActivity(text: 'Hello there'),
      () => repo.toggleFollow(9),
    ];

    graphql.refuses = true;
    for (final action in actions) {
      await expectLater(action(), throwsA(isA<AniListException>()));
    }
    expect(told, isEmpty);

    graphql.refuses = false;
    for (final action in actions) {
      await action();
    }
    await pumpEventQueue();
    expect(told, [
      isA<ActivityChanged>()
          .having((c) => c.activityId, 'activityId', 5)
          .having((c) => c.isLiked, 'isLiked', isTrue)
          .having((c) => c.likeCount, 'likeCount', 3)
          .having((c) => c.isSubscribed, 'isSubscribed', isNull),
      isA<ActivityChanged>()
          .having((c) => c.isSubscribed, 'isSubscribed', isTrue)
          .having((c) => c.isLiked, 'isLiked', isNull),
      isA<ActivityDeleted>().having((c) => c.activityId, 'activityId', 5),
      isA<ActivityPosted>().having((c) => c.activity.id, 'activity', 6),
      isA<FollowChanged>()
          .having((c) => c.userId, 'userId', 9)
          .having((c) => c.isFollowing, 'isFollowing', isTrue),
    ]);
  });
}
