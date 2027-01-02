import 'dart:convert';

import 'package:anix/data/services/app_update_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('reads accents in the notes of a manifest without charset', () async {
    const notes = 'Episódios de um só título, "39 – 42"';
    final manifest = jsonEncode({
      'versionCode': 10,
      'versionName': '1.7.0',
      'apkUrl': 'https://github.com/x/y/releases/download/v1.7.0/anix.apk',
      'sha256': 'a' * 64,
      'sizeBytes': 1,
      'notes': {'en': notes, 'pt': notes},
    });
    final service = AppUpdateService(
      client: MockClient(
        (_) async => http.Response.bytes(
          utf8.encode(manifest),
          200,
          headers: {'content-type': 'application/octet-stream'},
        ),
      ),
    );

    final update = await service.fetchLatest();
    expect(update.notes['pt'], notes);
  });

  test('what is not a manifest is a failure, not "no update"', () async {
    for (final response in [
      http.Response('Not Found', 404),
      http.Response('{"versionCode": 10}', 200),
      http.Response('<html></html>', 200),
    ]) {
      final service = AppUpdateService(
        client: MockClient((_) async => response),
      );
      await expectLater(service.fetchLatest(), throwsException);
    }
  });
}
