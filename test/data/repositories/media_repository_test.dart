import 'dart:convert';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/tag_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'getWeeklyAiringSchedule reads seven local days, page after page',
    () async {
      final requestedPages = <int>[];
      late Map<String, dynamic> sent;
      final client = MockClient((req) async {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        final vars = body['variables'] as Map<String, dynamic>;
        final page = vars['page'] as int;
        requestedPages.add(page);
        sent = vars;
        final hasNext = page < 5;
        return http.Response(
          jsonEncode({
            'data': {
              'Page': {
                'pageInfo': {'hasNextPage': hasNext, 'currentPage': page},
                'airingSchedules': [
                  {
                    'episode': page,
                    'airingAt': 1700000000 + page * 100,
                    'media': {
                      'id': page,
                      'type': 'ANIME',
                      'title': {'userPreferred': 'Anime $page'},
                    },
                  },
                ],
              },
            },
          }),
          200,
        );
      });

      final graphql = AniListGraphqlService(client: client);
      final mediaRepo = MediaRepository(graphqlService: graphql);

      final schedule = await mediaRepo.getWeeklyAiringSchedule();
      expect(requestedPages, [1, 2, 3, 4, 5]);
      expect(schedule.length, 5);

      final now = DateTime.now();
      int midnight(int days) =>
          DateTime(
            now.year,
            now.month,
            now.day + days,
          ).millisecondsSinceEpoch ~/
          1000;
      // AniList answers with what airs between both, neither included.
      expect(sent['airingAtGreater'], midnight(0) - 1);
      expect(sent['airingAtLesser'], midnight(7));

      graphql.close();
    },
  );

  test(
    'saveEntry sends dates, clears with nulls and parses them back',
    () async {
      late Map<String, dynamic> sent;
      final client = MockClient((req) async {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        sent = body['variables'] as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'data': {
              'SaveMediaListEntry': {
                'id': 5,
                'mediaId': 1,
                'status': 'COMPLETED',
                'progress': 12,
                'startedAt': {'year': 2026, 'month': 7, 'day': 1},
                'completedAt': {'year': null, 'month': null, 'day': null},
                'media': {'id': 1, 'type': 'ANIME'},
              },
            },
          }),
          200,
        );
      });
      final graphql = AniListGraphqlService(client: client);
      addTearDown(graphql.close);
      final repo = MediaRepository(graphqlService: graphql);
      final told = <int>[];
      repo.savedEntries.listen((entry) => told.add(entry.progress));

      final saved = await repo.saveEntry(
        mediaId: 1,
        status: MediaListStatus.completed,
        progress: 12,
        startedAt: const FuzzyDate(year: 2026, month: 7, day: 1),
        completedAt: FuzzyDate.empty,
      );

      expect(sent['startedAt'], {'year': 2026, 'month': 7, 'day': 1});
      expect(sent['completedAt'], {'year': null, 'month': null, 'day': null});
      expect(saved.startedAt, const FuzzyDate(year: 2026, month: 7, day: 1));
      expect(saved.completedAt.isEmpty, isTrue);

      await repo.saveEntry(
        mediaId: 1,
        status: MediaListStatus.current,
        progress: 1,
      );
      expect(sent.containsKey('startedAt'), isFalse, reason: 'left unchanged');
      await pumpEventQueue();
      expect(told, [12, 12], reason: 'both saves');
    },
  );

  test('getUserList keeps which of their own lists each title is in', () async {
    Map<String, dynamic> entry(int id) => {
      'id': id,
      'mediaId': id,
      'status': 'CURRENT',
      'media': {
        'id': id,
        'type': 'ANIME',
        'title': {'userPreferred': 'Anime $id'},
      },
    };
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'data': {
            'MediaListCollection': {
              'lists': [
                {
                  'name': 'Watching',
                  'isCustomList': false,
                  'entries': [entry(1), entry(2)],
                },
                {
                  'name': 'Classics',
                  'isCustomList': true,
                  'entries': [entry(1)],
                },
                {
                  'name': 'With friends',
                  'isCustomList': true,
                  'entries': [entry(1)],
                },
              ],
            },
          },
        }),
        200,
      ),
    );
    final graphql = AniListGraphqlService(client: client);
    final entries = await MediaRepository(
      graphqlService: graphql,
    ).getUserList(userName: 'someone', type: MediaType.anime);
    final byId = {for (final e in entries) e.mediaId: e};
    expect(byId.length, 2);
    expect(byId[1]!.customLists, ['Classics', 'With friends']);
    expect(byId[2]!.customLists, isEmpty);
    graphql.close();
  });

  test(
    'setFavourite toggles only what differs and refreshes the details',
    () async {
      var isFavourite = true;
      var toggles = 0;
      var detailReads = 0;
      Map<String, dynamic>? toggled;
      final client = MockClient((req) async {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        final document = body['query'] as String;
        if (document.contains('ToggleFavourite')) {
          toggles++;
          isFavourite = !isFavourite;
          toggled = body['variables'] as Map<String, dynamic>;
          return http.Response('{"data":{"ToggleFavourite":{}}}', 200);
        }
        if (document.contains('externalLinks')) detailReads++;
        return http.Response(
          jsonEncode({
            'data': {
              'Media': {'id': 7, 'type': 'MANGA', 'isFavourite': isFavourite},
            },
          }),
          200,
        );
      });
      final graphql = AniListGraphqlService(client: client);
      addTearDown(graphql.close);
      final repo = MediaRepository(graphqlService: graphql);

      final media = await repo.getMediaDetails(7);
      expect(media.isFavourite, isTrue);

      await repo.setFavourite(media, favourite: true);
      expect(toggles, 0, reason: 'it already is one');

      await repo.setFavourite(media, favourite: false);
      expect(toggles, 1);
      expect(toggled, {'mangaId': 7});
      expect((await repo.getMediaDetails(7)).isFavourite, isFalse);
      expect(detailReads, 2);
    },
  );

  test('getListTags keeps what a filter may show', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'data': {
            'MediaListCollection': {
              'lists': [
                {
                  'entries': [
                    {
                      'mediaId': 1,
                      'media': {
                        'tags': [
                          {'name': 'Pirates', 'rank': 98},
                          {'name': 'Kaiju', 'rank': 10},
                          {
                            'name': 'Tragedy',
                            'rank': 81,
                            'isMediaSpoiler': true,
                          },
                          {'name': 'Bondage', 'rank': 60, 'isAdult': true},
                        ],
                      },
                    },
                  ],
                },
              ],
            },
          },
        }),
        200,
      ),
    );
    final graphql = AniListGraphqlService(client: client);
    addTearDown(graphql.close);
    final repo = MediaRepository(graphqlService: graphql);
    expect(await repo.getListTags(userName: 'a', type: MediaType.anime), {
      1: {'Pirates'},
    });
  });

  test('tags go in the search and are listed by name', () async {
    final sent = <Map<String, dynamic>>[];
    final client = MockClient((request) async {
      sent.add(jsonDecode(request.body) as Map<String, dynamic>);
      return http.Response(
        jsonEncode({
          'data': {
            'MediaTagCollection': [
              {'name': 'Pirates'},
              {'name': 'Bondage', 'isAdult': true},
              {'name': 'Isekai'},
            ],
          },
        }),
        200,
      );
    });
    final graphql = AniListGraphqlService(client: client);
    addTearDown(graphql.close);
    final repo = MediaRepository(graphqlService: graphql);
    expect(await repo.getTagNames(), ['Isekai', 'Pirates']);
    await repo.discoverMedia(
      tags: const TagFilter(included: {'Pirates'}, excluded: {'Isekai'}),
    );
    final variables = sent.last['variables'] as Map<String, dynamic>;
    expect(variables['tagIn'], ['Pirates']);
    expect(variables['tagNotIn'], ['Isekai']);
  });

  test('getSeriesLinks tells the seasons from what else there is', () async {
    Map<String, Object> edge(int id, String relation, [String? format]) => {
      'relationType': relation,
      'node': {
        'id': id,
        'type': 'ANIME',
        'format': format ?? 'TV',
        'isAdult': id == 6,
        'title': {'userPreferred': 'Anime $id'},
      },
    };
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'data': {
            'MediaListCollection': {
              'lists': [
                {
                  'entries': [
                    {
                      'mediaId': 1,
                      'media': {
                        'relations': {
                          'edges': [
                            edge(2, 'SEQUEL'),
                            edge(3, 'SIDE_STORY'),
                            edge(4, 'CHARACTER'),
                            edge(5, 'SPIN_OFF', 'MUSIC'),
                            edge(6, 'ALTERNATIVE'),
                          ],
                        },
                      },
                    },
                  ],
                },
              ],
            },
          },
        }),
        200,
      ),
    );
    final links = await MediaRepository(
      graphqlService: AniListGraphqlService(client: client),
    ).getSeriesLinks(userName: 'me', type: MediaType.anime);
    expect(links.pairs, [(1, 2)]);
    expect(links.linked.keys, [2]);
    // Crossovers, music videos and hidden adult titles are left out.
    expect(links.related[1]!.map((r) => r.media.id), [3]);
  });
}
