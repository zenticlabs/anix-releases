import 'package:anix/ui/core/utils/svg_path.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('draws absolute and relative lines, curves and arcs', () {
    expect(
      parseSvgPath('M2 3h4v5H2Z').getBounds(),
      const Rect.fromLTRB(2, 3, 6, 8),
    );
    final circle = parseSvgPath(
      'M12 15.5a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7Z',
    );
    expect(circle.contains(const Offset(12, 12)), isTrue);
    expect(circle.contains(const Offset(15, 15)), isFalse);
    // Flags stuck to the number after them, and a smooth curve.
    expect(
      parseSvgPath('M0 0a4 4 0 0 1.16 8.87').getBounds().bottom,
      greaterThan(8),
    );
    expect(
      parseSvgPath('M0 0c0 2 2 2 2 0s2-2 2 0').contains(const Offset(1, 1)),
      isTrue,
    );
  });

  test('refuses what it does not know', () {
    expect(() => parseSvgPath('M0 0Q1 1 2 2'), throwsFormatException);
  });
}
