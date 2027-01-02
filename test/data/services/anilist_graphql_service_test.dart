import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/anilist_rate_limiter.dart';
import 'package:anix/domain/models/anilist_exception.dart';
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
    'AniListGraphqlService invalidateCache prevents stale in-flight write and clears coalescing',
    () async {
      final firstCompleter = Completer<http.Response>();
      int callCount = 0;
      final client = MockClient((request) async {
        callCount++;
        if (callCount == 1) {
          return firstCompleter.future;
        }
        return http.Response(
          jsonEncode({
            'data': {'value': 'fresh'},
          }),
          200,
        );
      });
      final service = AniListGraphqlService(client: client);

      final staleFuture = service.query(
        'query { value }',
        cacheTtl: const Duration(minutes: 5),
      );

      service.invalidateCache();

      final freshResult = await service.query(
        'query { value }',
        cacheTtl: const Duration(minutes: 5),
      );
      expect(freshResult['value'], 'fresh');
      expect(callCount, 2);

      firstCompleter.complete(
        http.Response(
          jsonEncode({
            'data': {'value': 'stale'},
          }),
          200,
        ),
      );
      await staleFuture;

      final cachedAfter = await service.query(
        'query { value }',
        cacheTtl: const Duration(minutes: 5),
      );
      expect(cachedAfter['value'], 'fresh');
      expect(callCount, 2);
      service.close();
    },
  );

  test('AniListGraphqlService never coalesces concurrent mutations', () async {
    int mutationCalls = 0;
    final gate = Completer<void>();
    final client = MockClient((request) async {
      mutationCalls++;
      await gate.future;
      return http.Response(
        jsonEncode({
          'data': {'ok': mutationCalls},
        }),
        200,
      );
    });
    final service = AniListGraphqlService(client: client);

    final f1 = service.query('mutation { SaveMediaListEntry { id } }');
    final f2 = service.query('mutation { SaveMediaListEntry { id } }');
    gate.complete();
    await Future.wait([f1, f2]);

    expect(mutationCalls, 2);
    service.close();
  });

  test(
    'AniListGraphqlService retries transient 503 for queries and shares 429 cooldown',
    () async {
      int calls = 0;
      final client = MockClient((request) async {
        calls++;
        if (calls == 1) {
          return http.Response('unavailable', 503);
        }
        if (calls == 2) {
          return http.Response(
            jsonEncode({
              'data': {'ok': true},
            }),
            200,
          );
        }
        return http.Response(
          'rate limited',
          429,
          headers: {'retry-after': '30'},
        );
      });
      final service = AniListGraphqlService(client: client);

      final res = await service.query('query { ok }');
      expect(res['ok'], isTrue);
      expect(calls, 2);

      // 429 triggers cooldown so immediate subsequent request fails fast without hitting network.
      await expectLater(
        service.query('query { two }'),
        throwsA(isA<AniListException>()),
      );
      expect(calls, 3);
      await expectLater(
        service.query('query { three }'),
        throwsA(isA<AniListException>()),
      );
      expect(calls, 3);
      service.close();
    },
  );

  test(
    'AniListGraphqlService extracts validation details and UserRepository enforces min 5 chars',
    () async {
      final gql = AniListGraphqlService(
        client: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'errors': [
                {
                  'message': 'validation',
                  'status': 400,
                  'validation': {
                    'text': ['The text must be at least 5 characters.'],
                  },
                },
              ],
            }),
            400,
          );
        }),
      );

      expect(
        () => gql.query('mutation { SaveTextActivity(text: "hi") { id } }'),
        throwsA(
          predicate<AniListException>(
            (e) => e.code == AniListErrorCode.statusTooShort && e.detail == '5',
          ),
        ),
      );

      final emailVerifyGql = AniListGraphqlService(
        client: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'errors': [
                {
                  'message': 'validation',
                  'validation': {
                    'user': [
                      'Please verify your email address before posting.',
                    ],
                  },
                },
              ],
            }),
            400,
          );
        }),
      );

      expect(
        () => emailVerifyGql.query(
          'mutation { SaveTextActivity(text: "abc") { id } }',
        ),
        throwsA(
          predicate<AniListException>(
            (e) => e.code == AniListErrorCode.emailNotVerified,
          ),
        ),
      );

      var called = false;
      final noCallGql = AniListGraphqlService(
        client: MockClient((_) async {
          called = true;
          return http.Response('{}', 200);
        }),
      );
      final repo = UserRepository(
        graphqlService: noCallGql,
        mediaRepository: MediaRepository(graphqlService: noCallGql),
      );

      await expectLater(
        () => repo.postTextActivity(text: 'abcd'),
        throwsA(
          predicate<AniListException>(
            (e) => e.code == AniListErrorCode.statusTooShort && e.detail == '5',
          ),
        ),
      );
      expect(called, isFalse);
    },
  );

  test(
    'query sends the session token, an explicit token wins, none for guests',
    () async {
      final seen = <String?>[];
      final service = AniListGraphqlService(
        client: MockClient((request) async {
          seen.add(request.headers['Authorization']);
          return http.Response(
            jsonEncode({
              'data': {'ok': true},
            }),
            200,
          );
        }),
      );

      await service.query('query A { ok }');
      service.sessionToken = ' tok_session ';
      expect(service.hasSessionToken, isTrue);
      await service.query('query B { ok }');
      await service.query('query C { ok }', accessToken: 'tok_explicit');
      service.sessionToken = null;
      await service.query('query D { ok }');

      expect(seen, [null, 'Bearer tok_session', 'Bearer tok_explicit', null]);
      expect(service.hasSessionToken, isFalse);
    },
  );

  test('offline failures do not use up the rate-limit quota', () async {
    final gql = AniListGraphqlService(
      client: MockClient((_) async => throw const SocketException('offline')),
    );
    for (var i = 0; i < 40; i++) {
      await expectLater(
        gql.query('query { Viewer { id } }', variables: {'i': i}),
        throwsA(
          predicate<AniListException>(
            (e) => e.code == AniListErrorCode.offline,
          ),
        ),
      );
    }
    gql.close();
  });

  test('a burst 429 without Retry-After is retried, not a cooldown', () async {
    var calls = 0;
    final gql = AniListGraphqlService(
      client: MockClient((_) async {
        calls++;
        if (calls == 1) {
          return http.Response(
            '{"data":null,"errors":[{"message":"Too Many Requests.","status":429}]}',
            429,
          );
        }
        return http.Response(
          jsonEncode({
            'data': {'ok': calls},
          }),
          200,
        );
      }),
    );

    final first = await gql.query('query A { ok }');
    expect(first['ok'], 2);
    // No app-wide cooldown: the next screen's request goes straight out.
    final second = await gql.query('query B { ok }');
    expect(second['ok'], 3);
    gql.close();
  });

  test('a cold start burst keeps few requests on the wire at once', () async {
    var active = 0;
    var peak = 0;
    final gql = AniListGraphqlService(
      client: MockClient((_) async {
        active++;
        peak = active > peak ? active : peak;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        active--;
        return http.Response(
          jsonEncode({
            'data': {'ok': true},
          }),
          200,
        );
      }),
    );

    // What launching on a tab plus the shared session loads fire together.
    await Future.wait([
      for (var i = 0; i < 8; i++)
        gql.query('query { ok }', variables: {'i': i}),
    ]);
    expect(peak, AniListRateLimiter.maxConcurrent);
    gql.close();
  });

  test('optional queries skip instead of eating the reserved quota', () async {
    var sent = 0;
    final service = AniListGraphqlService(
      client: MockClient((_) async {
        sent++;
        return http.Response(
          jsonEncode({
            'data': {'ok': true},
          }),
          200,
        );
      }),
    );
    final budget = AniListRateLimiter().freeSlots;
    final allowed = budget - AniListGraphqlService.optionalReserve;
    for (var i = 0; i < allowed; i++) {
      await service.query('query Q$i { ok }');
    }
    expect(service.hasSpareCapacity, isFalse);
    await expectLater(
      service.query('query S { ok }', optional: true),
      throwsA(
        isA<AniListException>().having(
          (e) => e.code,
          'code',
          AniListErrorCode.rateLimited,
        ),
      ),
    );
    expect(sent, allowed);

    // Regular queries still go out from the reserve.
    await service.query('query R { ok }');
    expect(sent, allowed + 1);
  });

  test('optional queries skip while AniList asks to wait', () async {
    var sent = 0;
    final service = AniListGraphqlService(
      client: MockClient((_) async {
        sent++;
        return http.Response('{}', 429, headers: {'retry-after': '30'});
      }),
    );
    addTearDown(service.close);
    expect(service.hasSpareCapacity, isTrue);
    await expectLater(service.query('query A { a }'), throwsA(anything));
    expect(service.hasSpareCapacity, isFalse);
    await expectLater(
      service.query('query B { b }', optional: true),
      throwsA(anything),
    );
    expect(sent, 1);
  });

  test('a new account setting asks again for everything cached', () async {
    var sent = 0;
    final service = AniListGraphqlService(
      client: MockClient((_) async {
        sent++;
        return http.Response(
          jsonEncode({
            'data': {'ok': true},
          }),
          200,
        );
      }),
    );
    addTearDown(service.close);
    Future<void> load() => service.query(
      'query A { a }',
      cacheTtl: const Duration(minutes: 5),
      publicData: true,
    );
    await load();
    await load();
    expect(sent, 1);
    service.resetCache();
    await load();
    expect(sent, 2);
  });

  test('public data stays cached after a mutation', () async {
    var sent = 0;
    final service = AniListGraphqlService(
      client: MockClient((_) async {
        sent++;
        return http.Response(
          jsonEncode({
            'data': {'ok': true},
          }),
          200,
        );
      }),
    );
    addTearDown(service.close);
    const ttl = Duration(minutes: 5);
    Future<void> load() async {
      await service.query('query A { a }', cacheTtl: ttl, publicData: true);
      await service.query('query B { b }', cacheTtl: ttl);
    }

    await load();
    service.invalidateCache();
    await load();
    expect(sent, 3);
  });

  test(
    'what is dropped while on its way is not cached when it arrives',
    () async {
      const document = 'query A { a }';
      const ttl = Duration(minutes: 5);
      for (final (:name, :drop, :keeps) in [
        (
          name: 'resetCache',
          drop: (AniListGraphqlService s) => s.resetCache(),
          keeps: false,
        ),
        (
          name: 'dropCached',
          drop: (AniListGraphqlService s) => s.dropCached(document),
          keeps: false,
        ),
        (
          name: 'invalidateCache',
          drop: (AniListGraphqlService s) => s.invalidateCache(),
          keeps: true,
        ),
      ]) {
        final answers = <Completer<http.Response>>[];
        final service = AniListGraphqlService(
          client: MockClient((_) {
            answers.add(Completer());
            return answers.last.future;
          }),
        );
        addTearDown(service.close);
        http.Response answer(String value) => http.Response(
          jsonEncode({
            'data': {'a': value},
          }),
          200,
        );
        Future<Map<String, dynamic>> read() =>
            service.query(document, cacheTtl: ttl, publicData: true);

        final first = read();
        await pumpEventQueue();
        drop(service);
        answers.single.complete(answer('old'));
        expect((await first)['a'], 'old');

        final second = read();
        await pumpEventQueue();
        if (answers.length > 1) answers.last.complete(answer('new'));
        expect((await second)['a'], keeps ? 'old' : 'new', reason: name);
      }
    },
  );

  test(
    'waits for the quota by default, fails at once with no maxWait',
    () async {
      var now = DateTime(2026, 12, 15, 12);
      final sleeps = <Duration>[];
      final service = AniListGraphqlService(
        rateLimiter: AniListRateLimiter(
          now: () => now,
          sleep: (d) async {
            sleeps.add(d);
            now = now.add(d);
          },
        ),
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'data': {'ok': true},
            }),
            200,
          ),
        ),
      );
      addTearDown(service.close);
      for (var i = 0; i < 26; i++) {
        await service.query('query Q$i { ok }');
      }
      await expectLater(
        service.query('query Batch { ok }', maxWait: Duration.zero),
        throwsA(
          isA<AniListException>().having(
            (e) => e.retryAfterSeconds,
            'retryAfterSeconds',
            60,
          ),
        ),
      );
      expect((await service.query('query Screen { ok }'))['ok'], isTrue);
      expect(sleeps, hasLength(1));
    },
  );
}
