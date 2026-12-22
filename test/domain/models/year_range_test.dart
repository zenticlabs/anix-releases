import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/year_range.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bounds AniList start dates around the whole years', () {
    const range = YearRange(2015, 2017);
    expect(range.startDateGreater, 20149999);
    expect(range.startDateLesser, 20180000);
    expect(range.isSingle, isFalse);
    // A title known only by its year (20150000) still falls inside.
    expect(20150000 > range.startDateGreater, isTrue);
    expect(const YearRange.single(2016), const YearRange(2016, 2016));
  });

  test('offers years from the first title of each type', () {
    expect(YearRange.firstYear(MediaType.anime), 1907);
    expect(YearRange.firstYear(MediaType.manga), 1923);
    expect(YearRange.lastYear(DateTime(2026, 12, 17)), 2027);
  });
}
