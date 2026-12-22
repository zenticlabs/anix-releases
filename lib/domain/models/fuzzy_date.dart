import 'package:anix/domain/utils/json_reading.dart';

/// AniList `FuzzyDate`: any part may be missing (e.g. only the year).
class FuzzyDate {
  const FuzzyDate({this.year, this.month, this.day});

  factory FuzzyDate.fromDateTime(DateTime date) =>
      FuzzyDate(year: date.year, month: date.month, day: date.day);

  /// Parses `{year, month, day}`; anything else is an empty date.
  factory FuzzyDate.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return empty;
    return FuzzyDate(
      year: json.integerOrNull('year'),
      month: json.integerOrNull('month'),
      day: json.integerOrNull('day'),
    );
  }

  static const empty = FuzzyDate();

  final int? year;
  final int? month;
  final int? day;

  bool get isEmpty => year == null;

  /// The date as a [DateTime], filling a missing month/day with 1.
  DateTime? toDateTime() =>
      year == null ? null : DateTime(year!, month ?? 1, day ?? 1);

  /// `FuzzyDateInput`; all-null clears the date on AniList.
  Map<String, int?> toJson() => {'year': year, 'month': month, 'day': day};

  @override
  bool operator ==(Object other) =>
      other is FuzzyDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);
}
