import 'dart:convert';

import 'package:anix/data/services/json_decoding.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads small and big answers alike', () async {
    final small = {'título': '進撃の巨人'};
    final big = {
      'entries': [for (var i = 0; i < 20000; i++) '進撃の巨人 $i'],
    };
    expect(await decodeJsonObject(utf8.encode(jsonEncode(small))), small);
    expect(await decodeJsonObject(utf8.encode(jsonEncode(big))), big);
  });

  test('anything but an object is a format error', () {
    for (final text in ['', '[]', '<html>', '"text"', '{"cut":']) {
      expect(
        decodeJsonObject(utf8.encode(text)),
        throwsFormatException,
        reason: text,
      );
    }
  });
}
