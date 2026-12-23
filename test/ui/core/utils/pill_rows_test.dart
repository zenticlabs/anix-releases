import 'package:anix/ui/core/utils/pill_rows.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  int count(List<double> widths, {int rows = 2}) =>
      countInRows(widths, maxWidth: 100, rows: rows, spacing: 10);

  test('fills each row, the spacing counted', () {
    expect(count([45, 45, 45, 45, 45]), 4);
    expect(count([45, 46, 44, 45]), 3);
    expect(count([45, 45, 45], rows: 1), 2);
  });

  test('something wider than the row takes one alone', () {
    expect(count([300, 300, 10]), 2);
  });

  test('counts all when they fit', () {
    expect(count([]), 0);
    expect(count([20, 20]), 2);
  });
}
