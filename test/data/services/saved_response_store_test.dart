import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/saved_response_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Uint8List _answer(Map<String, dynamic> data) =>
    utf8.encode(jsonEncode({'data': data}));

void main() {
  late Directory root;
  SavedResponseStore open() => SavedResponseStore(directory: () async => root);

  setUp(() => root = Directory.systemTemp.createTempSync('anix_saved'));
  tearDown(() => root.deleteSync(recursive: true));

  List<File> files() =>
      root.listSync(recursive: true).whereType<File>().toList();

  test('keeps answers between launches, until cleared', () async {
    await open().write('key', _answer({'a': 1}));
    final store = open();
    expect(await store.read('key'), {'a': 1});
    expect(await store.read('other'), isNull);
    await store.update('key', (data) => {...data, 'b': 2});
    expect(await store.read('key'), {'a': 1, 'b': 2});
    await store.clear();
    expect(await store.read('key'), isNull);
    await store.write('key', _answer({'a': 3}));
    expect(await store.read('key'), {'a': 3});
  });

  test('an edit that changes nothing writes nothing', () async {
    await open().write('key', _answer({'a': 1}));
    final longAgo = DateTime(2026);
    files().single.setLastModifiedSync(longAgo);
    await open().update('key', (data) => data);
    expect(files().single.lastModifiedSync(), longAgo);
  });

  test('a broken file reads as nothing, an old one is dropped', () async {
    await open().write('key', _answer({'a': 1}));
    files().single.writeAsStringSync('{"a":');
    expect(await open().read('key'), isNull);
    files().single.setLastModifiedSync(
      DateTime.now().subtract(const Duration(days: 40)),
    );
    await open().write('other', _answer({'b': 1}));
    expect(await open().read('key'), isNull);
    expect(files(), hasLength(1));
  });

  group('service', () {
    var answer = 'first';
    AniListGraphqlService launch(String token) => AniListGraphqlService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'data': {'value': answer},
          }),
          200,
        ),
      ),
      savedResponses: open(),
    )..sessionToken = token;

    test('saves only what readSaved asked for, per account', () async {
      answer = 'first';
      final service = launch('token-a');
      expect(await service.readSaved('query Tab'), isNull);
      await service.query('query Tab');
      await service.query('query Other');
      await service.updateSaved('query Nothing', (data) => {});
      expect(await service.readSaved('query Tab'), {'value': 'first'});

      final next = launch('token-a');
      expect(await next.readSaved('query Tab'), {'value': 'first'});
      expect(await next.readSaved('query Other'), isNull);
      expect(await launch('token-b').readSaved('query Tab'), isNull);
      expect(files().single.path, isNot(contains('token')));

      await next.updateSaved('query Tab', (_) => {'value': 'edited'});
      expect(await launch('token-a').readSaved('query Tab'), {
        'value': 'edited',
      });
      await next.clearSaved();
      expect(await launch('token-a').readSaved('query Tab'), isNull);
    });

    test('an answer from before a mutation is not saved', () async {
      final service = launch('t');
      await service.readSaved('query Tab');
      final late = service.query('query Tab');
      service.invalidateCache();
      await late;
      expect(await service.readSaved('query Tab'), isNull);
    });
  });
}
