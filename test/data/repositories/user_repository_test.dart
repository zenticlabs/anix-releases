import 'dart:convert';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/notification_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/notification_queries.dart';
import 'package:anix/data/services/queries/user_queries.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/stub_graphql_service.dart';

/// A full page of titles being watched, [own] of them the viewer's, and a
/// second page with one more.
class _CurrentMediaGraphql extends AniListGraphqlService {
  _CurrentMediaGraphql(this.own);

  final int own;
  int pages = 0;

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
    pages++;
    final first = variables['page'] == 1;
    return {
      'Page': {
        'mediaList': [
          for (var id = first ? 1 : 99; id < (first ? 51 : 100); id++)
            {
              'id': id,
              'status': 'CURRENT',
              'progress': 1,
              'updatedAt': 1,
              'user': {'id': first && id <= own ? 1 : 2, 'name': 'U$id'},
              'media': {'id': id, 'type': 'ANIME'},
            },
        ],
      },
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('a name nobody has is userNotFound, a server failure is not', () async {
    Future<Object?> errorFor(int status) async {
      final graphql = AniListGraphqlService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'errors': [
                {'message': 'Not Found.', 'status': status},
              ],
              'data': {'User': null},
            }),
            status,
          ),
        ),
      );
      final repo = UserRepository(
        graphqlService: graphql,
        mediaRepository: MediaRepository(graphqlService: graphql),
      );
      try {
        await repo.getFullUserProfile('@nobody');
        return null;
      } catch (e) {
        return e;
      }
    }

    expect(
      await errorFor(404),
      isA<AniListException>()
          .having((e) => e.code, 'code', AniListErrorCode.userNotFound)
          .having((e) => e.detail, 'detail', 'nobody'),
    );
    expect(
      await errorFor(400),
      isA<AniListException>().having(
        (e) => e.code,
        'code',
        AniListErrorCode.api,
      ),
    );
  });

  test(
    'UserRepository shows "Você e +1", drops viewer-only, keeps self feed',
    () async {
      final graphql = StubGraphqlService();
      final repo = UserRepository(
        graphqlService: graphql,
        mediaRepository: MediaRepository(graphqlService: graphql),
      );

      final groups = await repo.getFollowingCurrentMedia(
        excludeUserId: 1,
        excludeUsername: 'animefan',
      );
      expect(groups.length, 1);
      expect(groups.first.media.id, 500);
      expect(groups.first.includesViewer, isTrue);
      expect(groups.first.entries.length, 1);
      expect(groups.first.entries.first.user.name, 'asteristicco');
      expect(groups.first.watchersLabel(ptL10n), 'Você e asteristicco');

      final activities = await repo.getFollowingActivities();
      expect(activities.items.length, 2);

      final onMedia = await repo.getFollowingOnMedia(
        500,
        excludeUserId: 1,
        excludeUsername: 'animefan',
      );
      expect(onMedia.length, 1);
      expect(onMedia.first.user.name, 'asteristicco');
    },
  );

  for (final (own, pages) in [(12, 2), (3, 1)]) {
    test('$own own titles in the first page read $pages', () async {
      final graphql = _CurrentMediaGraphql(own);
      final groups = await UserRepository(
        graphqlService: graphql,
        mediaRepository: MediaRepository(graphqlService: graphql),
      ).getFollowingCurrentMedia(excludeUserId: 1);
      expect(graphql.pages, pages);
      expect(groups.length, 50 - own + (pages == 2 ? 1 : 0));
    });
  }

  test(
    'UserRepository fetches, posts, likes and deletes activity replies',
    () async {
      final graphql = StubGraphqlService();
      final repo = UserRepository(
        graphqlService: graphql,
        mediaRepository: MediaRepository(graphqlService: graphql),
      );

      final page = await repo.getActivityReplies(10);
      expect(page.items.length, 1);
      expect(page.items.first.text, '<b>Ótimo</b> episódio!');
      expect(page.items.first.user.name, 'asteristicco');

      final created = await repo.postActivityReply(10, text: 'Concordo demais');
      expect(created.id, 302);
      expect(created.text, 'Concordo demais');

      final liked = await repo.toggleActivityReplyLike(301);
      expect(liked.isLiked, isTrue);
      expect(liked.likeCount, 3);

      await repo.deleteActivityReply(302);
    },
  );

  test('getFollowingUsersPage reads one page and how many there are', () async {
    final pages = <Object?>[];
    final graphql = AniListGraphqlService(
      client: MockClient((req) async {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        pages.add((body['variables'] as Map<String, dynamic>)['page']);
        return http.Response(
          jsonEncode({
            'data': {
              'Page': {
                'pageInfo': {
                  'total': 1024,
                  'hasNextPage': true,
                  'currentPage': 1,
                },
                'following': [
                  {'id': 10, 'name': 'Alice'},
                ],
              },
            },
          }),
          200,
        );
      }),
    );
    final repo = UserRepository(
      graphqlService: graphql,
      mediaRepository: MediaRepository(graphqlService: graphql),
    );

    final page = await repo.getFollowingUsersPage(1);
    expect(pages, [1]);
    expect(page.items.single.name, 'Alice');
    expect(page.total, 1024);
    graphql.close();
  });

  test(
    'notificationsQuery avoids heavy nested activity fragments and getActivityById fetches activity details',
    () async {
      expect(
        NotificationQueries.notificationsQuery.contains('... on ListActivity'),
        isFalse,
      );
      expect(
        NotificationQueries.notificationsQuery.contains('... on TextActivity'),
        isFalse,
      );
      expect(
        NotificationQueries.notificationsQuery.contains('meanScore'),
        isFalse,
      );

      final gql = AniListGraphqlService(
        client: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'data': {
                'Activity': {
                  '__typename': 'TextActivity',
                  'id': 88,
                  'text': 'Texto completo da atividade',
                  'createdAt': 1700000000,
                  'likeCount': 3,
                  'isLiked': true,
                  'isSubscribed': true,
                  'replyCount': 1,
                  'user': {'id': 7, 'name': 'animefan'},
                },
              },
            }),
            200,
          );
        }),
      );
      final repo = NotificationRepository(graphqlService: gql);

      final item = await repo.getActivityById(88);
      expect(item, isNotNull);
      expect(item!.id, 88);
      expect(item.text, 'Texto completo da atividade');
      expect(item.isSubscribed, isTrue);

      gql.close();
    },
  );

  test(
    'UserRepository hides donatorBadge when donatorTier is 0 and shows when > 0',
    () async {
      var tier = 0;
      final client = MockClient((req) async {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        final query = body['query'] as String;
        if (query.contains('User(name:')) {
          return http.Response(
            jsonEncode({
              'data': {
                'User': {
                  'id': 42,
                  'name': 'Haruo',
                  'donatorTier': tier,
                  'donatorBadge': 'Donator',
                },
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'data': {
              'followersPage': {
                'pageInfo': {'total': 0},
                'followers': [],
              },
              'followingPage': {
                'pageInfo': {'total': 0},
                'following': [],
              },
              'activitiesPage': {
                'pageInfo': {'hasNextPage': false, 'currentPage': 1},
                'activities': [],
              },
            },
          }),
          200,
        );
      });

      final gql = AniListGraphqlService(client: client);
      final repo = UserRepository(
        graphqlService: gql,
        mediaRepository: MediaRepository(graphqlService: gql),
      );

      final nonDonator = await repo.getFullUserProfile(
        'Haruo',
        forceRefresh: true,
      );
      expect(nonDonator.donatorBadge, isNull);

      tier = 3;
      final donator = await repo.getFullUserProfile(
        'Haruo',
        forceRefresh: true,
      );
      expect(donator.donatorBadge, 'Donator');
    },
  );

  test('the light profile is reused by the full one', () async {
    final documents = <String>[];
    final gql = AniListGraphqlService(
      client: MockClient((req) async {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        documents.add(body['query'] as String);
        return http.Response(
          jsonEncode({
            'data': {
              'User': {'id': 42, 'name': 'Haruo'},
            },
          }),
          200,
        );
      }),
    );
    addTearDown(gql.close);
    final repo = UserRepository(
      graphqlService: gql,
      mediaRepository: MediaRepository(graphqlService: gql),
    );

    expect((await repo.getUserProfile('Haruo')).id, 42);
    await repo.getFullUserProfile('Haruo');
    expect(documents, [
      UserQueries.userFullProfileQuery,
      UserQueries.userSocialOverviewQuery,
    ]);
  });

  test(
    'a comparison reuses the profiles already read, unless forced',
    () async {
      final profiles = <Object?>[];
      final lists = <Object?>[];
      final gql = AniListGraphqlService(
        client: MockClient((req) async {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          final isProfile = body['query'] == UserQueries.userFullProfileQuery;
          final variables = body['variables'] as Map<String, dynamic>;
          (isProfile ? profiles : lists).add(variables.values.first);
          return http.Response(
            jsonEncode({
              'data': isProfile
                  ? {
                      'User': {'id': 1, 'name': variables['name']},
                    }
                  : {
                      'MediaListCollection': {'lists': <Object>[]},
                    },
            }),
            200,
          );
        }),
      );
      addTearDown(gql.close);
      final repo = UserRepository(
        graphqlService: gql,
        mediaRepository: MediaRepository(graphqlService: gql),
      );
      Future<void> compare({bool forceRefresh = false}) =>
          repo.loadDuoComparison(
            myUsername: 'bia',
            friendUsername: 'rafa',
            mediaType: MediaType.anime,
            forceRefresh: forceRefresh,
          );

      await repo.getUserProfile('bia');
      await compare();
      expect(profiles, ['bia', 'rafa']);
      await compare();
      expect(lists, ['bia', 'rafa']);
      await compare(forceRefresh: true);
      expect(profiles, ['bia', 'rafa', 'bia', 'rafa']);
      expect(lists, ['bia', 'rafa', 'bia', 'rafa']);
    },
  );

  test('setFavouriteCharacter toggles only what differs, then tells', () async {
    var isFavourite = true;
    final toggled = <Object?>[];
    var detailReads = 0;
    final graphql = AniListGraphqlService(
      client: MockClient((req) async {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        final document = body['query'] as String;
        if (document.contains('ToggleFavourite')) {
          isFavourite = !isFavourite;
          toggled.add(body['variables']);
          return http.Response('{"data":{"ToggleFavourite":{}}}', 200);
        }
        if (document.contains('description')) detailReads++;
        return http.Response(
          jsonEncode({
            'data': {
              for (final kind in ['Character', 'Staff'])
                kind: {'id': 40, 'isFavourite': isFavourite},
            },
          }),
          200,
        );
      }),
    );
    addTearDown(graphql.close);
    final repo = UserRepository(
      graphqlService: graphql,
      mediaRepository: MediaRepository(graphqlService: graphql),
    );
    final told = <bool>[];
    final changes = repo.changes.listen((change) {
      if (change is CharacterFavouriteChanged) told.add(change.isFavourite);
    });
    addTearDown(changes.cancel);
    const luffy = UserCharacterFavourite(id: 40, name: 'Luffy');

    expect((await repo.getCharacterDetail(40)).isFavourite, isTrue);
    await repo.setFavouriteCharacter(luffy, favourite: true);
    expect(toggled, isEmpty);
    await repo.setFavouriteCharacter(luffy, favourite: false);
    expect(toggled, [
      {'characterId': 40},
    ]);
    expect((await repo.getCharacterDetail(40)).isFavourite, isFalse);
    expect(detailReads, 2);
    await pumpEventQueue();
    expect(told, [true, false]);

    toggled.clear();
    const oda = UserStaffFavourite(id: 96881, name: 'Oda');
    await repo.setFavouriteStaff(oda, favourite: true);
    expect(toggled, [
      {'staffId': 96881},
    ]);
  });
}

final AppLocalizations ptL10n = lookupAppLocalizations(const Locale('pt'));
