/// What changed place between two orders of the same list: the fewest items
/// that, taken out, leave the others one after the other as they were. Of two
/// that only changed places, the one that came first. What is in one order
/// alone did not move.
Set<T> movedItems<T>(List<T> before, List<T> after) {
  final places = {for (final (i, item) in before.indexed) item: i};
  final common = [
    for (final item in after)
      if (places.containsKey(item)) item,
  ];
  // The longest run still in order: the last item of the best one of each
  // length, and the item before each.
  final ends = <int>[];
  final previous = List<int?>.filled(common.length, null);
  for (var i = 0; i < common.length; i++) {
    final place = places[common[i]]!;
    var low = 0;
    var high = ends.length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (places[common[ends[middle]]]! < place) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    if (low > 0) previous[i] = ends[low - 1];
    low == ends.length ? ends.add(i) : ends[low] = i;
  }
  final moved = common.toSet();
  for (int? i = ends.lastOrNull; i != null; i = previous[i]) {
    moved.remove(common[i]);
  }
  return moved;
}
