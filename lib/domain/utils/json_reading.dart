/// Reads an API answer without trusting it: a value that is missing or of
/// another type is the default (or null), never an error that would take the
/// whole screen down with it.
extension JsonReading on Map<String, dynamic> {
  int? integerOrNull(String key) => switch (this[key]) {
    final num value => value.toInt(),
    _ => null,
  };

  int integer(String key, [int fallback = 0]) => integerOrNull(key) ?? fallback;

  double decimal(String key) => switch (this[key]) {
    final num value => value.toDouble(),
    _ => 0,
  };

  String? textOrNull(String key) => switch (this[key]) {
    final String value => value,
    _ => null,
  };

  String text(String key, [String fallback = '']) =>
      textOrNull(key) ?? fallback;

  bool flag(String key, {bool fallback = false}) => switch (this[key]) {
    final bool value => value,
    _ => fallback,
  };

  Map<String, dynamic>? objectOrNull(String key) => switch (this[key]) {
    final Map<String, dynamic> value => value,
    _ => null,
  };

  Map<String, dynamic> object(String key) => objectOrNull(key) ?? const {};

  /// The objects of the list at [key].
  Iterable<Map<String, dynamic>> objects(String key) => _listOf(key);

  /// The texts of the list at [key].
  List<String> texts(String key) => _listOf<String>(key).toList();

  /// The largest picture at [key], one of AniList's `{ large medium }`.
  String? pictureUrl(String key) {
    final picture = object(key);
    return picture.textOrNull('large') ?? picture.textOrNull('medium');
  }

  Iterable<T> _listOf<T>(String key) => switch (this[key]) {
    final List<dynamic> list => list.whereType<T>(),
    _ => const [],
  };
}
