import 'dart:convert';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/year_range.dart';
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

  test('moveEntries saves several titles in one request', () async {
    final requests = <Map<String, dynamic>>[];
    final graphql = AniListGraphqlService(
      client: MockClient((req) async {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        requests.add(body['variables'] as Map<String, dynamic>);
        return http.Response(
          jsonEncode({
            'data': {
              'UpdateMediaListEntries': [
                for (final id in [5, 6])
                  {
                    'id': id,
                    'mediaId': id * 10,
                    'status': 'COMPLETED',
                    'progress': 12,
                    'media': {'id': id * 10, 'type': 'ANIME'},
                  },
              ],
            },
          }),
          200,
        );
      }),
    );
    addTearDown(graphql.close);
    final repo = MediaRepository(graphqlService: graphql);
    final told = <int>[];
    repo.savedEntries.listen((entry) => told.add(entry.id));

    final saved = await repo.moveEntries(
      [5, 6],
      status: MediaListStatus.completed,
      completedAt: FuzzyDate.empty,
    );
    expect(requests.single, {
      'ids': [5, 6],
      'status': 'COMPLETED',
      'completedAt': {'year': null, 'month': null, 'day': null},
    });
    expect([for (final entry in saved) entry.mediaId], [50, 60]);
    await pumpEventQueue();
    expect(told, [5, 6]);

    await repo.moveEntries([5, 6], status: MediaListStatus.current);
    expect(requests.last.containsKey('completedAt'), isFalse);
  });

  test('after each kind of edit the list is asked for again', () async {
    var reads = 0;
    const entry = {
      'id': 5,
      'mediaId': 50,
      'status': 'CURRENT',
      'media': {'id': 50, 'type': 'ANIME'},
    };
    final graphql = AniListGraphqlService(
      client: MockClient((req) async {
        final query = (jsonDecode(req.body) as Map)['query'] as String;
        if (query.contains('MediaListCollection')) reads++;
        return http.Response(
          jsonEncode({
            'data': {
              'MediaListCollection': {'lists': <Object>[]},
              'SaveMediaListEntry': entry,
              'UpdateMediaListEntries': [entry],
              'DeleteMediaListEntry': {'deleted': true},
            },
          }),
          200,
        );
      }),
    );
    addTearDown(graphql.close);
    final repo = MediaRepository(graphqlService: graphql);
    Future<void> read() =>
        repo.getUserList(userName: 'haruo', type: MediaType.anime);

    await read();
    await read();
    expect(reads, 1, reason: 'kept while nothing changes');
    final edits = <String, Future<Object?> Function()>{
      'save': () => repo.saveEntry(
        mediaId: 50,
        status: MediaListStatus.current,
        progress: 1,
      ),
      'move': () => repo.moveEntries([5], status: MediaListStatus.completed),
      'delete': () => repo.deleteEntry(entryId: 5),
    };
    for (final MapEntry(key: name, value: edit) in edits.entries) {
      final before = reads;
      await edit();
      await read();
      expect(reads, before + 1, reason: name);
    }
  });

  test("another person's list comes with the system they score in", () async {
    late String asked;
    final client = MockClient((request) async {
      asked = request.body;
      return http.Response(
        jsonEncode({
          'data': {
            'MediaListCollection': {
              'user': {
                'mediaListOptions': {'scoreFormat': 'POINT_100'},
              },
              'lists': [
                {
                  'name': 'Watching',
                  'isCustomList': false,
                  'entries': [
                    for (final id in [1, 2])
                      {
                        'id': id,
                        'mediaId': id,
                        'status': 'CURRENT',
                        'score': 85,
                        'media': {
                          'id': id,
                          'type': 'ANIME',
                          'isAdult': id == 2,
                          'title': {'userPreferred': 'Anime $id'},
                        },
                      },
                  ],
                },
              ],
            },
          },
        }),
        200,
      );
    });
    final graphql = AniListGraphqlService(client: client);
    addTearDown(graphql.close);
    final list = await MediaRepository(
      graphqlService: graphql,
    ).getPersonList(userName: 'someone', type: MediaType.anime);
    expect(asked, contains('scoreFormat'));
    expect(list.scoreFormat, 'POINT_100');
    expect(list.entries.single.mediaId, 1, reason: 'adult titles stay out');
  });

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
    // No type asked for: anime and manga together.
    expect(variables, isNot(contains('type')));
  });

  test('one season of one year goes by its own year, not by dates', () async {
    final sent = <Map<String, dynamic>>[];
    final client = MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      sent.add(body['variables'] as Map<String, dynamic>);
      return http.Response(jsonEncode({'data': <String, dynamic>{}}), 200);
    });
    final graphql = AniListGraphqlService(client: client);
    addTearDown(graphql.close);
    final repo = MediaRepository(graphqlService: graphql);
    Future<Map<String, dynamic>> search(
      YearRange years, [
      MediaSeason? season,
    ]) async {
      await repo.discoverMedia(season: season, years: years);
      return sent.last;
    }

    final winter = await search(
      const YearRange.single(2026),
      MediaSeason.winter,
    );
    expect(winter['season'], 'WINTER');
    expect(winter['seasonYear'], 2026);
    expect(winter.keys, isNot(contains('startDateGreater')));

    for (final byDate in [
      await search(const YearRange(2025, 2026), MediaSeason.winter),
      await search(const YearRange.single(2026)),
    ]) {
      expect(byDate.keys, isNot(contains('seasonYear')));
      expect(byDate, containsPair('startDateLesser', 20270000));
    }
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
