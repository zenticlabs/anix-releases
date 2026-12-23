import 'dart:async';

import 'package:anix/data/repositories/streaming_link_repository.dart';
import 'package:anix/data/services/link_redirect_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const old = 'http://www.crunchyroll.com/date-a-live';
  const current = 'https://www.crunchyroll.com/series/GYEX5E1G6/date-a-live';

  (StreamingLinkRepository, List<String>) repository(
    Future<http.Response> Function(http.Request request) answer,
  ) {
    final asked = <String>[];
    return (
      StreamingLinkRepository(
        service: LinkRedirectService(
          client: MockClient((request) {
            asked.add('${request.method} ${request.url}');
            return answer(request);
          }),
        ),
      ),
      asked,
    );
  }

  http.Response redirect(String to) =>
      http.Response('', 301, headers: {'location': to}, isRedirect: true);

  test('an old Crunchyroll link becomes the one its app opens', () async {
    final (links, asked) = repository(
      (request) async => request.url.isScheme('http')
          ? redirect('https://www.crunchyroll.com/date-a-live')
          : redirect('/series/GYEX5E1G6/date-a-live'),
    );

    expect(await links.openableUrl(old), current);
    expect(await links.openableUrl(old), current);
    expect(asked, [
      'HEAD http://www.crunchyroll.com/date-a-live',
      'HEAD https://www.crunchyroll.com/date-a-live',
    ]);
  });

  test('other links open as they are, asking nobody', () async {
    final (links, asked) = repository((_) async => http.Response('', 500));

    for (final url in [
      current,
      'https://www.crunchyroll.com/pt-br/watch/G1/x',
      'https://www.netflix.com/title/70299043',
      'https://notcrunchyroll.com/date-a-live',
    ]) {
      expect(await links.openableUrl(url), url);
    }
    expect(asked, isEmpty);
  });

  test(
    'keeps the old link when the site refuses, errs or leads away',
    () async {
      for (final answer in <Future<http.Response> Function()>[
        () async => http.Response('', 403),
        () async => throw http.ClientException('offline'),
        () async => redirect('https://example.com/series/G1/x'),
      ]) {
        final (links, _) = repository((_) => answer());
        expect(await links.openableUrl(old), old);
      }
    },
  );

  testWidgets('does not wait long for an answer', (tester) async {
    final (links, _) = repository((_) => Completer<http.Response>().future);
    String? opened;
    unawaited(links.openableUrl(old).then((url) => opened = url));

    await tester.pump(const Duration(seconds: 1));
    expect(opened, isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(opened, old);
  });
}
