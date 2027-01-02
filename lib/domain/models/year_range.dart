import 'package:anix/domain/models/media.dart';

/// Years a search is narrowed to, by start date: one year when [from]
/// equals [to].
class YearRange {
  const YearRange(this.from, this.to) : assert(from <= to);

  const YearRange.single(int year) : this(year, year);

  final int from;
  final int to;

  bool get isSingle => from == to;

  /// The oldest start year on AniList: the first anime is from 1907, the
  /// first manga from 1923. Nothing older is worth offering.
  static int firstYear(MediaType? type) =>
      type == MediaType.manga ? 1923 : 1907;

  /// The newest year worth offering: AniList lists titles announced for
  /// next year.
  static int lastYear(DateTime now) => now.year + 1;

  /// AniList's `startDate_greater` (a FuzzyDateInt, YYYYMMDD; unknown
  /// month and day are 00, so the day before the year is `YYYY-1` 9999).
  int get startDateGreater => from * 10000 - 1;

  /// AniList's `startDate_lesser`: the first day after [to].
  int get startDateLesser => (to + 1) * 10000;

  @override
  bool operator ==(Object other) =>
      other is YearRange && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}
