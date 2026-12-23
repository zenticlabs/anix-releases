/// The looks of the picture that shares someone's year.
enum YearCardStyle {
  /// How many titles, and the favorite of the year.
  poster,

  /// The three best scored titles.
  podium,

  /// The best title of each month.
  months,

  /// The most numbers: hours, genres and a bar per month.
  numbers;

  /// Whether the user can put Suri on it.
  bool get hasSuri => this == poster;
}
