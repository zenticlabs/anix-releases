import 'package:anix/ui/features/profile/views/widgets/stats/stats_bubble_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('packed bubbles stay inside, apart and big enough to tap', () {
    const size = Size(298, 280);
    for (final counts in [
      [19, 13, 10, 10, 8, 7, 6, 5],
      [60, 4, 3, 2, 1, 1, 1, 1],
      [1, 1, 1, 1, 1, 1, 1, 1],
      [5, 5, 5],
    ]) {
      final circles = packBubbles(counts, size);
      expect(circles, hasLength(counts.length));
      for (var i = 0; i < circles.length; i++) {
        final circle = circles[i];
        expect(circle.width, greaterThanOrEqualTo(44), reason: '$counts');
        expect(circle.left, greaterThan(-0.01));
        expect(circle.top, greaterThan(-0.01));
        expect(circle.right, lessThan(size.width + 0.01));
        expect(circle.bottom, lessThan(size.height + 0.01));
        for (var j = i + 1; j < circles.length; j++) {
          expect(
            (circle.center - circles[j].center).distance,
            greaterThanOrEqualTo((circle.width + circles[j].width) / 2),
          );
        }
      }
    }
  });
}
