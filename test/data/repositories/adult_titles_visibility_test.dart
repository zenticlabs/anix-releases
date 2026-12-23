import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/notification_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/data/services/queries/activity_queries.dart';
import 'package:anix/data/services/queries/media_queries.dart';
import 'package:anix/data/services/queries/notification_queries.dart';
import 'package:anix/data/services/queries/person_queries.dart';
import 'package:anix/data/services/queries/user_queries.dart';
import 'package:anix/domain/models/account_options.dart';
import 'package:anix/domain/models/media.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_auth.dart';

const _safe = 1;
const _adult = 2;

Map<String, dynamic> _title(int id) => {
  'id': id,
  'type': 'ANIME',
  'isAdult': id == _adult,
  'title': {'userPreferred': 'T$id'},
};

/// Answers every read with one ordinary title and one adult one.
class _MixedGraphql extends AniListGraphqlService {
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
    const ids = [_safe, _adult];
    final user = {'id': 9, 'name': 'friend'};
    final activities = [
      for (final id in ids)
        {
          '__typename': 'ListActivity',
          'id': id,
          'status': 'watched episode',
          'progress': '1',
          'createdAt': 100,
          'user': user,
          'media': _title(id),
        },
    ];
    final nodes = [for (final id in ids) _title(id)];
    return switch (document) {
      UserQueries.accountOptionsQuery => {
        'Viewer': {
          'id': 7,
          'options': {'displayAdultContent': true},
        },
      },
      UserQueries.viewerQuery => {
        'Viewer': {'id': 8, 'name': 'other'},
      },
      MediaQueries.airingScheduleQuery => {
        'Page': {
          'pageInfo': {'hasNextPage': false},
          'airingSchedules': [
            for (final id in ids)
              {'id': id, 'episode': 1, 'airingAt': 100, 'media': _title(id)},
          ],
        },
      },
      MediaQueries.mediaDetailQuery || MediaQueries.recommendationsQuery => {
        'Media': {
          ..._title(50),
          'relations': {
            'edges': [
              for (final id in ids)
                {'relationType': 'SEQUEL', 'node': _title(id)},
            ],
          },
          'recommendations': {
            'nodes': [
              for (final id in ids) {'mediaRecommendation': _title(id)},
            ],
          },
        },
      },
      MediaQueries.mediaListCollectionQuery => {
        'MediaListCollection': {
          'lists': [
            {
              'name': 'Watching',
              'isCustomList': false,
              'entries': [
                for (final id in ids)
                  {
                    'id': id,
                    'mediaId': id,
                    'status': 'CURRENT',
                    'media': _title(id),
                  },
              ],
            },
          ],
        },
      },
      MediaQueries.searchSuggestionsQuery => {
        'characters': {
          'characters': [
            for (final id in ids)
              {
                'id': id,
                'name': {'userPreferred': 'C$id'},
                'media': {
                  'nodes': [_title(id)],
                },
              },
          ],
        },
        'Page': {'media': <Object>[]},
      },
      PersonQueries.characterDetailQuery => {
        'Character': {
          'id': 5,
          'media': {
            'edges': [
              for (final node in nodes) {'node': node},
            ],
          },
        },
      },
      UserQueries.followingCurrentMediaQuery => {
        'Page': {
          'mediaList': [
            for (final id in ids)
              {
                'id': id,
                'status': 'CURRENT',
                'progress': 1,
                'updatedAt': 1,
                'user': user,
                'media': _title(id),
              },
          ],
        },
      },
      UserQueries.userFullProfileQuery => {
        'User': {
          ...user,
          'favourites': {
            'anime': {'nodes': nodes},
          },
        },
      },
      UserQueries.userSocialOverviewQuery => {
        'activitiesPage': {'activities': activities},
      },
      ActivityQueries.followingFeedActivitiesQuery ||
      ActivityQueries.userFeedActivitiesQuery => {
        'Page': {'activities': activities},
      },
      NotificationQueries.notificationsQuery => {
        'Page': {
          'notifications': [
            for (final id in ids)
              {
                'id': id,
                'type': 'RELATED_MEDIA_ADDITION',
                'createdAt': 100,
                'media': _title(id),
              },
          ],
        },
      },
      _ => throw StateError('Unexpected query: $document'),
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MixedGraphql graphql;
  late AuthStorageService storage;
  late AccountOptionsRepository options;
  late MediaRepository media;
  late UserRepository users;
  late NotificationRepository notifications;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    graphql = _MixedGraphql()..sessionToken = 'tok';
    storage = AuthStorageService(secureStorage: MemorySecureStorage('tok'));
    options = AccountOptionsRepository(
      graphqlService: graphql,
      storage: storage,
    );
    media = MediaRepository(graphqlService: graphql, accountOptions: options);
    users = UserRepository(
      graphqlService: graphql,
      mediaRepository: media,
      accountOptions: options,
    );
    notifications = NotificationRepository(
      graphqlService: graphql,
      accountOptions: options,
    );
  });

  /// The titles each screen's read answers with.
  Future<Map<String, List<int>>> shown() async {
    List<int> ids(Iterable<Media?> items) => [for (final m in items) m!.id];
    final detail = await media.getMediaDetails(50);
    final profile = await users.getFullUserProfile('friend');
    final suggestions = await media.searchSuggestions(
      'x',
      type: MediaType.anime,
    );
    return {
      'calendar': ids(
        (await media.getWeeklyAiringSchedule()).map((s) => s.media),
      ),
      'relations': ids(detail.relations.map((r) => r.media)),
      'recommendations': ids(detail.recommendations),
      'because you liked': ids(await media.recommendationsFor(50)),
      'character titles': ids((await users.getCharacterDetail(5)).media),
      'character search': [
        for (final c in suggestions.characters) c.character.id,
      ],
      'feed': [
        for (final a in (await users.getFollowingActivities()).items) a.id,
      ],
      'profile activity': [
        for (final a in (await users.getUserFeedActivities(9)).items) a.id,
      ],
      'friends watching': ids(
        (await users.getFollowingCurrentMedia()).map((g) => g.media),
      ),
      'favourites': ids(profile.favourites.anime),
      'notifications': [
        for (final n in (await notifications.getNotifications()).items) n.id,
      ],
      "someone's list": [
        for (final e in await media.getVisibleUserList(
          userName: 'friend',
          type: MediaType.anime,
        ))
          e.mediaId,
      ],
    };
  }

  test('every screen leaves adult titles out by default', () async {
    final result = await shown();
    for (final MapEntry(key: screen, value: ids) in result.entries) {
      expect(ids, [_safe], reason: screen);
    }
  });

  test('every screen shows them to an account that asked for them', () async {
    await options.load();
    final result = await shown();
    for (final MapEntry(key: screen, value: ids) in result.entries) {
      expect(ids, unorderedEquals([_safe, _adult]), reason: screen);
    }
  });

  test("the user's own list is never cut", () async {
    final entries = await media.getUserList(
      userName: 'me',
      type: MediaType.anime,
    );
    expect(entries.map((e) => e.mediaId), unorderedEquals([_safe, _adult]));
  });

  group('the choice is forgotten when the account changes:', () {
    final changes = <String, Future<void> Function(AuthRepository)>{
      'signing out': (auth) => auth.signOut(),
      'entering as guest': (auth) => auth.enterAsGuest(),
      'another sign-in': (auth) => auth.signInWithToken('tok_other'),
    };
    for (final MapEntry(key: name, value: change) in changes.entries) {
      test(name, () async {
        await options.load();
        await storage.saveScoreFormat('POINT_3');
        expect(options.includeAdult, isTrue);

        await change(
          AuthRepository(
            graphqlService: graphql,
            storageService: storage,
            accountOptions: options,
          ),
        );
        // Even once someone else signs in, and after a relaunch.
        graphql.sessionToken = 'tok_other';
        expect(options.includeAdult, isFalse);
        expect(await storage.getShowAdultContent(), isFalse);
        expect(await storage.getScoreFormat(), isNull);
        final relaunched = AccountOptionsRepository(
          graphqlService: graphql,
          storage: storage,
        );
        await relaunched.restore();
        expect(relaunched.includeAdult, isFalse);
      });
    }
  });

  test('a guest never sees them, whatever an older version saved', () async {
    await storage.saveShowAdultContent(true);
    await options.restore();
    expect(options.includeAdult, isTrue);
    graphql.sessionToken = null;
    expect(options.includeAdult, isFalse);
  });

  test('the option defaults to off', () {
    expect(const AccountOptions().displayAdultContent, isFalse);
  });
}
