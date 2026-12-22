/// The looks of the picture that shares someone's year.
enum YearCardStyle {
  /// How many titles, next to Suri, and the favorite of the year.
  poster,

  /// The three best scored titles, Suri lying on the first one.
  podium,

  /// The best title of each month.
  months,

  /// The most numbers: hours, genres and a bar per month.
  numbers;

  /// Whether Suri is on it, unless the user leaves her out.
  bool get hasSuri => this == poster || this == podium;
}
