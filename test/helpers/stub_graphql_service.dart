import 'dart:async';

import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/activity_queries.dart';
import 'package:anix/data/services/queries/user_queries.dart';
import 'package:flutter_test/flutter_test.dart';

class StubGraphqlService extends AniListGraphqlService {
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
  }) async {
    if (document == UserQueries.followingCurrentMediaQuery ||
        document == UserQueries.followingOnMediaQuery) {
      return {
        'Page': {
          'mediaList': [
            {
              'id': 1,
              'status': 'CURRENT',
              'score': 0,
              'progress': 36,
              'updatedAt': 200,
              'user': {'id': 1, 'name': 'animefan'},
              'media': {
                'id': 500,
                'type': 'ANIME',
                'title': {'userPreferred': 'Dragon Ball Super'},
              },
            },
            {
              'id': 2,
              'status': 'CURRENT',
              'score': 8,
              'progress': 12,
              'updatedAt': 300,
              'user': {'id': 2, 'name': 'asteristicco'},
              'media': {
                'id': 500,
                'type': 'ANIME',
                'title': {'userPreferred': 'Dragon Ball Super'},
              },
            },
            {
              'id': 3,
              'status': 'CURRENT',
              'score': 9,
              'progress': 36,
              'updatedAt': 400,
              'user': {'id': 1, 'name': 'animefan'},
              'media': {
                'id': 501,
                'type': 'ANIME',
                'title': {'userPreferred': 'Gintama'},
              },
            },
          ],
        },
      };
    }
    if (document == ActivityQueries.followingFeedActivitiesQuery) {
      return {
        'Page': {
          'pageInfo': {'hasNextPage': false, 'currentPage': 1},
          'activities': [
            {
              '__typename': 'TextActivity',
              'id': 10,
              'text': 'Minha postagem',
              'createdAt': 100,
              'likeCount': 0,
              'isLiked': false,
              'replyCount': 0,
              'user': {'id': 1, 'name': 'animefan'},
            },
            {
              '__typename': 'TextActivity',
              'id': 11,
              'text': 'Post do amigo',
              'createdAt': 110,
              'likeCount': 1,
              'isLiked': false,
              'replyCount': 0,
              'user': {'id': 2, 'name': 'asteristicco'},
            },
          ],
        },
      };
    }
    if (document == ActivityQueries.activityRepliesQuery) {
      return {
        'Page': {
          'pageInfo': {'total': 1, 'currentPage': 1, 'hasNextPage': false},
          'activityReplies': [
            {
              'id': 301,
              'activityId': variables['activityId'] ?? 10,
              'text': '<b>Ótimo</b> episódio!',
              'createdAt': 120,
              'likeCount': 2,
              'isLiked': false,
              'user': {'id': 2, 'name': 'asteristicco'},
            },
          ],
        },
      };
    }
    if (document == ActivityQueries.saveActivityReplyMutation) {
      return {
        'SaveActivityReply': {
          'id': 302,
          'activityId': variables['activityId'] ?? 10,
          'text': variables['text'] ?? '',
          'createdAt': 130,
          'likeCount': 0,
          'isLiked': false,
          'user': {'id': 1, 'name': 'TestUser'},
        },
      };
    }
    if (document == ActivityQueries.deleteActivityReplyMutation) {
      return {
        'DeleteActivityReply': {'deleted': true},
      };
    }
    if (document == ActivityQueries.toggleActivityReplyLikeMutation) {
      return {
        'ToggleLikeV2': {
          'id': variables['id'] ?? 301,
          'isLiked': true,
          'likeCount': 3,
        },
      };
    }
    return {};
  }
}
