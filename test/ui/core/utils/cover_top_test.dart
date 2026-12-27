import 'dart:typed_data';

import 'package:anix/ui/core/utils/cover_top.dart';
import 'package:flutter_test/flutter_test.dart';

/// A 100x140 gray picture whose points are [value] of their place.
CoverTop _measure(int Function(int x, int y) value) {
  final rgba = ByteData(100 * 140 * 4);
  for (var y = 0; y < 140; y++) {
    for (var x = 0; x < 100; x++) {
      for (var part = 0; part < 4; part++) {
        rgba.setUint8((y * 100 + x) * 4 + part, part == 3 ? 255 : value(x, y));
      }
    }
  }
  return CoverTop.measure(rgba, 100, 140);
}

void main() {
  test('a plain sky is calm, stripes behind the name are not', () {
    expect(_measure((_, _) => 120).detail, 0);
    expect(_measure((_, y) => 60 + y).isCalm, isTrue);
    expect(_measure((x, _) => x ~/ 3 % 2 * 200).isCalm, isFalse);
  });

  test('only what is behind the name counts', () {
    final top = _measure((x, y) => y > 30 ? (x + y) % 2 * 255 : 120);
    expect(top.isCalm, isTrue);
  });

  test('a dark cover needs no shade, a bright one a light one', () {
    expect(_measure((_, _) => 40).shade, 0);
    expect(_measure((_, _) => 255).shade, 0.3);
    expect(_measure((_, _) => 150).shade, inExclusiveRange(0, 0.3));
  });
}
