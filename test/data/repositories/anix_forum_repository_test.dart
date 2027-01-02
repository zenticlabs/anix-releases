import 'dart:io';

import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/data/services/anix_forum_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anix_forum_exception.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_anix_forum.dart';
import '../../helpers/fake_key_store.dart';

Matcher _fails(AniXForumErrorCode code) =>
    throwsA(isA<AniXForumException>().having((e) => e.code, 'code', code));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late FakeAniXForumServer server;
  late ForumStorage storage;
  late AniXForumRepository repository;

  setUp(() {
    server = FakeAniXForumServer();
    storage = ForumStorage();
    repository = AniXForumRepository(service: server.service, storage: storage);
    addTearDown(repository.close);
  });

  test(
    'reading makes no key; the first writing makes one and keeps it',
    () async {
      await repository.getHome();
      await repository.getMine();
      await repository.getBlocked();
      expect((await repository.getNews()).threads, isEmpty);
      expect(server.asked, ['GET home', 'GET news']);
      expect(server.calls.map((call) => call.key), everyElement(isNull));
      expect(storage.key, isNull);

      server.answers['POST threads'] = {'id': 12};
      final id = await repository.startThread(
        const AniXDraft(title: 'T', text: 'X', isPrivate: true),
        avatarUrl: 'https://s4.anilist.co/a.png',
      );
      expect(id, 12);
      expect(storage.key, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
      expect(server.calls.last.key, 'Bearer ${storage.key}');
      expect(server.calls.last.body, {
        'type': 'suggestion',
        'private': true,
        'title': 'T',
        'text': 'X',
        'name': 'Neko',
        'avatar': 'https://s4.anilist.co/a.png',
      });

      await repository.reply(12, 'hi', avatarUrl: 'https://evil.com/a.png');
      expect(storage.saved, 1);
      expect(server.calls.last.body, {'text': 'hi', 'name': 'Neko'});
    },
  );

  test('two writings at once share one new key', () async {
    await Future.wait([repository.markSeen(1), repository.markSeen(2)]);
    expect(storage.saved, 1);
    expect(server.calls.map((call) => call.key).toSet(), hasLength(1));
  });

  test('a phone that fails to read the key never makes another', () async {
    storage.isBroken = true;
    await expectLater(
      repository.markSeen(1),
      _fails(AniXForumErrorCode.keyNotSaved),
    );
    expect(storage.saved, 0);
    expect(server.calls, isEmpty);
    // What is public still opens.
    await repository.getHome();
    expect(server.calls.single.key, isNull);
  });

  test("the key outlives the failures of the phone's key store", () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({'anilist_user_id': 7});
    final keyStore = FakeKeyStore()..main['anix_forum_key_7'] = 'mine';
    final repository = AniXForumRepository(
      service: server.service,
      storage: AuthStorageService(),
    );
    addTearDown(repository.close);

    await repository.markSeen(1);
    keyStore.failures = 1;
    await repository.markSeen(1);
    expect(server.calls.map((call) => call.key), [
      'Bearer mine',
      'Bearer mine',
    ]);

    keyStore.isBroken = true;
    await expectLater(
      repository.markSeen(1),
      _fails(AniXForumErrorCode.keyNotSaved),
    );
    expect(server.calls, hasLength(2));
    expect(keyStore.main, {'anix_forum_key_7': 'mine'});

    keyStore.isBroken = false;
    await repository.markSeen(1);
    expect(server.calls.last.key, 'Bearer mine');
  });

  test('erasing forgets the key only once the server did it', () async {
    storage.key = 'k';
    server.answers['DELETE me'] = 'server';
    await expectLater(
      repository.eraseAll(),
      _fails(AniXForumErrorCode.unavailable),
    );
    expect(storage.key, 'k');
    server.answers.clear();
    await repository.eraseAll();
    expect(storage.key, isNull);
    // Without a key there is nothing to erase.
    await repository.eraseAll();
    expect(server.asked, ['DELETE me', 'DELETE me']);
  });

  test('tells the rest of the app what changed', () async {
    final changes = <AniXForumChange>[];
    final updates = <int>[];
    repository.changes.listen(changes.add);
    repository.updates.listen((thread) => updates.add(thread.votes));
    server.answers['PUT threads/3/vote'] = {'votes': 8};
    await repository.markSeen(3);
    await repository.deleteThread(3);
    await repository.setVote(
      AniXThread.tryParse(threadJson(3))!,
      isVoted: true,
    );
    await pumpEventQueue();
    expect(changes, [AniXForumChange.seen, AniXForumChange.threads]);
    expect(updates, [8]);
  });

  test("the server's errors and a dead network get their codes", () async {
    server.answers['GET threads/1?page=1'] = 'not_found';
    await expectLater(
      repository.getThread(1),
      _fails(AniXForumErrorCode.notFound),
    );
    server.answers['GET home'] = 'something new';
    await expectLater(
      repository.getHome(),
      _fails(AniXForumErrorCode.unavailable),
    );
    for (final (client, code) in [
      (
        MockClient((_) async => throw http.ClientException('no route')),
        AniXForumErrorCode.offline,
      ),
      (
        MockClient((_) async => throw const HandshakeException('cut')),
        AniXForumErrorCode.offline,
      ),
      (
        MockClient((_) async => http.Response('<html>', 502)),
        AniXForumErrorCode.unavailable,
      ),
    ]) {
      final service = AniXForumService(client: client, address: 'https://a.b');
      await expectLater(service.send('GET', 'home'), _fails(code));
    }
  });

  test('without an address the build has no AniX forum', () {
    expect(AniXForumService().isAvailable, isFalse);
    expect(repository.isAvailable, isTrue);
  });

  test('the terms are accepted once per account', () async {
    expect(await repository.termsAccepted(), isFalse);
    await repository.acceptTerms();
    expect(await repository.termsAccepted(), isTrue);
    storage.userId = 8;
    expect(await repository.termsAccepted(), isFalse);
  });

  group('a phone that speaks for AniX', () {
    test('is paired with a key of its own, never the one that wrote', () async {
      storage.key = 'mine';
      expect(await repository.isTeam(), isFalse);
      await repository.pair('the-code');
      final call = server.calls.single;
      expect((call.method, call.path), ('POST', 'pair'));
      expect(call.body, {'code': 'the-code'});
      expect(call.key, 'Bearer ${storage.teamKey}');
      expect(storage.teamKey, hasLength(43));
      expect(storage.key, 'mine');
      expect(await repository.isTeam(), isTrue);

      // Another account on the same phone is anyone.
      storage
        ..userId = null
        ..teamKey = null;
      expect(await repository.isTeam(), isFalse);
    });

    test('a code that no longer works pairs nothing', () async {
      server.answers['POST pair'] = 'not_found';
      await expectLater(
        repository.pair('old'),
        _fails(AniXForumErrorCode.codeExpired),
      );
      expect(storage.teamKey, isNull);
    });

    test('never sends a name or a picture', () async {
      storage
        ..key = 'mine'
        ..teamKey = 'team';
      const picture = 'https://s4.anilist.co/me.png';
      await repository.reply(1, 'Hi', avatarUrl: picture);
      await repository.startThread(
        const AniXDraft(title: 'A', text: 'B'),
        avatarUrl: picture,
      );
      await repository.answer(1, 'Hi', isMain: true);
      await repository.getHome();
      for (final call in server.calls) {
        expect(call.key, 'Bearer team');
        expect(call.body.keys, isNot(contains('name')));
        expect(call.body.keys, isNot(contains('avatar')));
        expect('${call.body}', isNot(contains('Neko')));
      }
    });

    test('writes nothing while the phone cannot tell who speaks', () async {
      storage
        ..key = 'mine'
        ..teamKey = 'team'
        ..isBroken = true;
      await expectLater(
        repository.reply(1, 'Hi'),
        _fails(AniXForumErrorCode.keyNotSaved),
      );
      expect(server.calls, isEmpty);
    });

    test('goes back to being anyone, with what it had written', () async {
      storage
        ..key = 'mine'
        ..teamKey = 'team';
      await repository.eraseAll();
      expect(server.calls, isEmpty, reason: 'only for people');
      await repository.stopModerating();
      expect(server.asked, ['DELETE me']);
      expect(server.calls.single.key, 'Bearer team');
      expect((storage.key, storage.teamKey), ('mine', null));
    });
  });
}
