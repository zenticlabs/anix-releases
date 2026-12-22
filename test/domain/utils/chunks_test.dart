import 'package:anix/domain/utils/chunks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cuts a list into parts, the last one shorter', () {
    expect([1, 2, 3, 4, 5].chunks(2), [
      [1, 2],
      [3, 4],
      [5],
    ]);
    expect(<int>[].chunks(2), isEmpty);
  });
}
