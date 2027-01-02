import 'package:anix/domain/utils/moved_items.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only the one that went up or down moved', () {
    expect(movedItems([1, 2, 3, 4], [4, 1, 2, 3]), {4});
    expect(movedItems([1, 2, 3, 4], [2, 3, 4, 1]), {1});
    expect(movedItems([1, 2, 3, 4, 5], [5, 3, 1, 2, 4]), {5, 3});
  });

  test('of two that changed places, the one that is now first', () {
    expect(movedItems([1, 2, 3], [2, 1, 3]), {2});
  });

  test('what came or left did not move', () {
    expect(movedItems([1, 2, 3], [9, 1, 3]), isEmpty);
    expect(movedItems(<int>[], [1, 2]), isEmpty);
    expect(movedItems([1, 2], <int>[]), isEmpty);
  });
}
