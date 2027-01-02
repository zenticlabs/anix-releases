import 'dart:convert';
import 'package:anix/data/repositories/mal_import_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'maps idMal, skips existing when overwrite=false, sends scoreRaw*10 & dates, falls back on batch error',
    () async {
      final recordedRequests = <Map<String, dynamic>>[];
      var batchFailTrigger = false;

      final gqlClient = MockClient((req) async {
        final payload = jsonDecode(req.body) as Map<String, dynamic>;
        recordedRequests.add(payload);
        final doc = payload['query'] as String;

        if (doc.contains('idMal_in')) {
          return http.Response(
            jsonEncode({
              'data': {
                'p0': {
                  'media': [
                    {'id': 101, 'idMal': 1},
                    {'id': 102, 'idMal': 2},
                  ],
                },
              },
            }),
            200,
          );
        }

        if (doc.contains('MediaListCollection')) {
          return http.Response(
            jsonEncode({
              'data': {
                'MediaListCollection': {
                  'lists': [
                    {
                      'entries': [
                        {'mediaId': 102},
                      ],
                    },
                  ],
                },
              },
            }),
            200,
          );
        }

        if (doc.contains('SaveMediaListEntry')) {
          if (batchFailTrigger && doc.contains('e1:')) {
            return http.Response(
              jsonEncode({
                'errors': [
                  {'message': 'Simulated batch error'},
                ],
              }),
              400,
            );
          }
          return http.Response(
            jsonEncode({
              'data': {
                'e0': {'id': 9001, 'mediaId': 101},
              },
            }),
            200,
          );
        }

        return http.Response(jsonEncode({'data': {}}), 200);
      });

      final graphql = AniListGraphqlService(client: gqlClient);
      final repo = MalImportRepository(
        graphqlService: graphql,
        batchDelay: Duration.zero,
      );

      final entries = [
        const MalListEntry(
          malId: 1,
          type: MediaType.anime,
          title: 'Cowboy Bebop',
          status: MediaListStatus.completed,
          progress: 26,
          score: 9,
          fallbackStartedAt: MalFuzzyDate(year: 2023, month: 1, day: 5),
        ),
        const MalListEntry(
          malId: 2,
          type: MediaType.anime,
          title: 'Existing Anime',
          status: MediaListStatus.current,
          progress: 3,
          score: 7,
        ),
        const MalListEntry(
          malId: 999999,
          type: MediaType.anime,
          title: 'Missing Show',
          status: MediaListStatus.planning,
          progress: 0,
          score: 0,
        ),
      ];

      final summary = await repo.importToAniList(
        username: 'TestUser',
        listEntries: entries,
        onProgress: (_) {},
        isCancelled: () => false,
      );

      expect(summary.importedListEntries, 1);
      expect(summary.skipped, 1);
      expect(summary.notFoundTitles, ['Missing Show']);
      expect(summary.failedTitles, isEmpty);

      final mutation = recordedRequests.last;
      final vars = mutation['variables'] as Map<String, dynamic>;
      expect(vars['m0'], 101);
      expect(vars['sr0'], 90);
      expect(vars['sa0'], {'year': 2023, 'month': 1, 'day': 5});

      // Now test batch failure -> individual save fallback when overwriteExisting=true.
      batchFailTrigger = true;
      final summaryOverwrite = await repo.importToAniList(
        username: 'TestUser',
        listEntries: entries.take(2).toList(),
        overwriteExisting: true,
        useFallbackDates: false,
        onProgress: (_) {},
        isCancelled: () => false,
      );
      expect(summaryOverwrite.importedListEntries, 2);
      expect(summaryOverwrite.skipped, 0);
    },
  );

  test(
    'matchAndCheckFavorites paginates Viewer.favourites and never toggles alreadyFavorited',
    () async {
      final toggleVars = <Map<String, dynamic>>[];

      final gqlClient = MockClient((req) async {
        final payload = jsonDecode(req.body) as Map<String, dynamic>;
        final doc = payload['query'] as String;
        final vars = payload['variables'] as Map<String, dynamic>;

        if (doc.contains('idMal_in') || doc.contains('characters(search:')) {
          return http.Response(
            jsonEncode({
              'data': {
                'animePage': {
                  'media': [
                    {
                      'id': 201,
                      'idMal': 1,
                      'title': {'userPreferred': 'Bebop'},
                      'coverImage': {'medium': null},
                    },
                    {
                      'id': 202,
                      'idMal': 5114,
                      'title': {'userPreferred': 'FMAB'},
                      'coverImage': {'medium': null},
                    },
                  ],
                },
                'c0': {
                  'characters': [
                    {
                      'id': 301,
                      'name': {'full': 'Spike Spiegel'},
                      'image': {'medium': null},
                    },
                  ],
                },
              },
            }),
            200,
          );
        }

        if (doc.contains('Viewer')) {
          final page = vars['page'] as int;
          if (page == 1) {
            return http.Response(
              jsonEncode({
                'data': {
                  'Viewer': {
                    'favourites': {
                      'anime': {
                        'nodes': [
                          {'id': 201},
                        ],
                        'pageInfo': {'hasNextPage': true},
                      },
                      'manga': {
                        'nodes': [],
                        'pageInfo': {'hasNextPage': false},
                      },
                      'characters': {
                        'nodes': [],
                        'pageInfo': {'hasNextPage': false},
                      },
                      'staff': {
                        'nodes': [],
                        'pageInfo': {'hasNextPage': false},
                      },
                      'studios': {
                        'nodes': [],
                        'pageInfo': {'hasNextPage': false},
                      },
                    },
                  },
                },
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'data': {
                'Viewer': {
                  'favourites': {
                    'anime': {
                      'nodes': [],
                      'pageInfo': {'hasNextPage': false},
                    },
                    'manga': {
                      'nodes': [],
                      'pageInfo': {'hasNextPage': false},
                    },
                    'characters': {
                      'nodes': [],
                      'pageInfo': {'hasNextPage': false},
                    },
                    'staff': {
                      'nodes': [],
                      'pageInfo': {'hasNextPage': false},
                    },
                    'studios': {
                      'nodes': [],
                      'pageInfo': {'hasNextPage': false},
                    },
                  },
                },
              },
            }),
            200,
          );
        }

        if (doc.contains('ToggleFavourite')) {
          toggleVars.add(vars);
          return http.Response(jsonEncode({'data': {}}), 200);
        }

        return http.Response(jsonEncode({'data': {}}), 200);
      });

      final repo = MalImportRepository(
        graphqlService: AniListGraphqlService(client: gqlClient),
        batchDelay: Duration.zero,
      );

      final matched = await repo.matchAndCheckFavorites(const [
        MalFavoriteItem(
          category: MalFavoriteCategory.anime,
          malId: 1,
          name: 'Cowboy Bebop',
        ),
        MalFavoriteItem(
          category: MalFavoriteCategory.anime,
          malId: 5114,
          name: 'FMAB',
        ),
        MalFavoriteItem(
          category: MalFavoriteCategory.character,
          malId: 1,
          name: 'Spiegel, Spike',
        ),
      ]);

      expect(matched[0].alreadyFavorited, isTrue);
      expect(matched[0].selected, isFalse);
      expect(matched[1].alreadyFavorited, isFalse);
      expect(matched[1].selected, isTrue);
      expect(matched[2].aniListId, 301);
      expect(matched[2].selected, isTrue);

      final summary = await repo.importToAniList(
        username: 'TestUser',
        favoritesToImport: matched,
        onProgress: (_) {},
        isCancelled: () => false,
      );

      expect(summary.importedFavorites, 2);
      expect(toggleVars, hasLength(1));
      expect(toggleVars.first.values.toList(), [202, 301]);
    },
  );

  test(
    'skips existing MAL IDs before lookup and batches up to 10 saves per request',
    () async {
      var idLookupCalls = 0;
      var saveCalls = 0;
      List<int>? lastLookedUpIds;

      final existingCollection = List.generate(300, (i) {
        final malId = i + 1;
        return {
          'mediaId': 5000 + malId,
          'media': {'idMal': malId},
        };
      });

      final gqlClient = MockClient((req) async {
        final payload = jsonDecode(req.body) as Map<String, dynamic>;
        final doc = payload['query'] as String;
        final vars = payload['variables'] as Map<String, dynamic>;

        if (doc.contains('MediaListCollection')) {
          return http.Response(
            jsonEncode({
              'data': {
                'MediaListCollection': {
                  'lists': [
                    {'entries': existingCollection},
                  ],
                },
              },
            }),
            200,
          );
        }

        if (doc.contains('idMal_in')) {
          idLookupCalls++;
          lastLookedUpIds = (vars['ids0'] as List<dynamic>).cast<int>();
          return http.Response(
            jsonEncode({
              'data': {
                'p0': {
                  'media': [
                    for (var k = 0; k < 7; k++)
                      {'id': 9000 + k, 'idMal': 1001 + k},
                  ],
                },
              },
            }),
            200,
          );
        }

        if (doc.contains('SaveMediaListEntry')) {
          saveCalls++;
          return http.Response(jsonEncode({'data': {}}), 200);
        }

        return http.Response(jsonEncode({'data': {}}), 200);
      });

      final repo = MalImportRepository(
        graphqlService: AniListGraphqlService(client: gqlClient),
        batchDelay: Duration.zero,
      );

      final entries = [
        for (var i = 1; i <= 300; i++)
          MalListEntry(
            malId: i,
            type: MediaType.anime,
            title: 'Existing $i',
            status: MediaListStatus.completed,
            progress: 12,
            score: 8,
          ),
        for (var k = 0; k < 7; k++)
          MalListEntry(
            malId: 1001 + k,
            type: MediaType.anime,
            title: 'New $k',
            status: MediaListStatus.completed,
            progress: 12,
            score: 8,
          ),
      ];

      final summary = await repo.importToAniList(
        username: 'TestUser',
        listEntries: entries,
        onProgress: (_) {},
        isCancelled: () => false,
      );

      expect(summary.skipped, 300);
      expect(summary.importedListEntries, 7);
      // Only the 7 non-existing IDs should be looked up (not the 300 skipped ones!).
      expect(idLookupCalls, 1);
      expect(lastLookedUpIds, [1001, 1002, 1003, 1004, 1005, 1006, 1007]);
      // Batch size 10 saves all 7 new entries in a single request.
      expect(saveCalls, 1);
    },
  );

  test(
    'a refused batch of favourites toggles only what is still missing',
    () async {
      final toggled = <List<Object?>>[];
      final gqlClient = MockClient((req) async {
        final payload = jsonDecode(req.body) as Map<String, dynamic>;
        final doc = payload['query'] as String;
        if (doc.contains('ToggleFavourite')) {
          final vars = payload['variables'] as Map<String, dynamic>;
          toggled.add(vars.values.toList());
          // The first went through before the second failed.
          return vars.length > 1
              ? http.Response('{"errors":[{"message":"Validation"}]}', 400)
              : http.Response('{"data":{}}', 200);
        }
        return http.Response(
          jsonEncode({
            'data': {
              'Viewer': {
                'favourites': {
                  'anime': {
                    'nodes': [
                      {'id': 201},
                    ],
                  },
                },
              },
            },
          }),
          200,
        );
      });
      final repo = MalImportRepository(
        graphqlService: AniListGraphqlService(client: gqlClient),
        batchDelay: Duration.zero,
      );

      final summary = await repo.importToAniList(
        username: 'TestUser',
        favoritesToImport: [
          for (final id in [201, 202])
            MalFavoriteItem(
              category: MalFavoriteCategory.anime,
              malId: id,
              name: 'Anime $id',
              aniListId: id,
              selected: true,
            ),
        ],
        onProgress: (_) {},
        isCancelled: () => false,
      );

      expect(toggled, [
        [201, 202],
        [202],
      ]);
      expect(summary.importedFavorites, 2);
      expect(summary.failedTitles, isEmpty);
    },
  );

  test('halts mid-import when cancelled', () async {
    final gqlClient = MockClient((req) async {
      final payload = jsonDecode(req.body) as Map<String, dynamic>;
      final doc = payload['query'] as String;
      if (doc.contains('idMal_in')) {
        return http.Response(
          jsonEncode({
            'data': {
              'p0': {
                'media': [
                  for (var i = 1; i <= 12; i++) {'id': 10 + i, 'idMal': i},
                ],
              },
            },
          }),
          200,
        );
      }
      return http.Response(jsonEncode({'data': {}}), 200);
    });

    final repo = MalImportRepository(
      graphqlService: AniListGraphqlService(client: gqlClient),
      batchDelay: Duration.zero,
    );

    var cancel = false;
    final summary = await repo.importToAniList(
      username: 'TestUser',
      overwriteExisting: true,
      listEntries: List.generate(
        12,
        (i) => MalListEntry(
          malId: i + 1,
          type: MediaType.anime,
          title: 'Item $i',
          status: MediaListStatus.completed,
          progress: 12,
          score: 8,
        ),
      ),
      onProgress: (p) {
        if (p.imported >= 10) {
          cancel = true;
        }
      },
      isCancelled: () => cancel,
    );

    expect(summary.cancelled, isTrue);
    expect(summary.importedListEntries, 10);
  });

  test(
    'cancelled while asking what got through, every favourite sent counts as '
    'sent',
    () async {
      var cancel = false;
      final client = MockClient((req) async {
        final query = (jsonDecode(req.body) as Map<String, dynamic>)['query'];
        // The answer to the favourites gets lost.
        if ((query as String).contains('ToggleFavourite')) {
          return http.Response('', 500);
        }
        cancel = true;
        return http.Response(
          jsonEncode({
            'data': {
              'Viewer': {
                'favourites': {
                  'anime': {
                    'nodes': [
                      {'id': 201},
                    ],
                    'pageInfo': {'hasNextPage': true},
                  },
                },
              },
            },
          }),
          200,
        );
      });
      const favorites = [
        MalFavoriteItem(
          category: MalFavoriteCategory.anime,
          malId: 1,
          name: 'Bebop',
          aniListId: 201,
          selected: true,
        ),
        MalFavoriteItem(
          category: MalFavoriteCategory.anime,
          malId: 2,
          name: 'FMAB',
          aniListId: 202,
          selected: true,
        ),
      ];
      final summary =
          await MalImportRepository(
            graphqlService: AniListGraphqlService(client: client),
            batchDelay: Duration.zero,
          ).importToAniList(
            username: 'TestUser',
            favoritesToImport: favorites,
            onProgress: (_) {},
            isCancelled: () => cancel,
          );
      expect(summary.cancelled, isTrue);
      expect(summary.sentFavorites, favorites.toSet());
    },
  );

  test('favourites AniList had no quota for were not sent', () async {
    var cancel = false;
    final client = MockClient(
      (_) async => http.Response('', 429, headers: {'retry-after': '60'}),
    );
    final summary =
        await MalImportRepository(
          graphqlService: AniListGraphqlService(client: client),
          batchDelay: Duration.zero,
        ).importToAniList(
          username: 'TestUser',
          favoritesToImport: const [
            MalFavoriteItem(
              category: MalFavoriteCategory.anime,
              malId: 1,
              name: 'Bebop',
              aniListId: 201,
              selected: true,
            ),
          ],
          onProgress: (progress) => cancel |=
              progress.phase.kind == MalImportStepKind.waitingRateLimit,
          isCancelled: () => cancel,
        );
    expect(summary.cancelled, isTrue);
    expect(summary.sentFavorites, isEmpty);
  });

  test('a big list is written and read back the same', () async {
    final repo = MalImportRepository(graphqlService: AniListGraphqlService());
    final file = await repo.writeXml(
      username: 'haruo',
      type: MediaType.manga,
      entries: [
        for (var i = 1; i <= 500; i++)
          MalListEntry(
            malId: i,
            type: MediaType.manga,
            title: 'Manga $i',
            status: MediaListStatus.completed,
            progress: i,
            score: 7,
          ),
      ],
      useFallbackDates: true,
    );
    expect(file.fileName, 'mangalist_haruo.xml');
    final read = await repo.readXml(file.bytes);
    expect(read.mangaEntries, hasLength(500));
    expect(read.mangaEntries.last.title, 'Manga 500');
    expect(read.mangaEntries.last.type, MediaType.manga);
    expect(read.mangaEntries.last.status, MediaListStatus.completed);
  });
}
