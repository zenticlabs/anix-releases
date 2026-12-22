import 'dart:math' as math;

extension Chunks<T> on List<T> {
  /// This list cut into parts of [size]; the last one may be shorter.
  List<List<T>> chunks(int size) => [
    for (var i = 0; i < length; i += size)
      sublist(i, math.min(i + size, length)),
  ];
}
