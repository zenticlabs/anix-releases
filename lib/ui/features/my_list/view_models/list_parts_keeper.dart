import 'package:anix/domain/models/media_list_entry.dart';

/// The titles of one status inside All.
typedef ListPart = ({MediaListStatus status, List<MediaListEntry> entries});

/// Splits All in a part for each status and holds the titles where they are in
/// theirs while it is on screen. One that changes status goes to the top of its
/// new part.
class ListPartsKeeper {
  static const order = [
    MediaListStatus.current,
    MediaListStatus.planning,
    MediaListStatus.completed,
    MediaListStatus.paused,
    MediaListStatus.dropped,
  ];

  Object? _key;
  Map<MediaListStatus, List<int>> _ids = const {};

  /// How many times a title has changed part.
  int get moves => _moves;
  int _moves = 0;

  /// [entries], in the order they take when the list opens, each in the part
  /// [partOf] tells. The order held is the one of [key].
  List<ListPart> split(
    Object key,
    List<MediaListEntry> entries, {
    required MediaListStatus Function(MediaListEntry entry) partOf,
  }) {
    final byId = {for (final entry in entries) entry.mediaId: entry};
    final fresh = {for (final status in order) status: <int>[]};
    for (final entry in entries) {
      fresh[partOf(entry)]?.add(entry.mediaId);
    }
    if (key == _key) {
      final before = _ids;
      final known = {for (final ids in before.values) ...ids};
      var hasMoved = false;
      for (final MapEntry(key: status, value: ids) in fresh.entries) {
        final now = ids.toSet();
        final kept = [
          for (final id in before[status] ?? const <int>[])
            if (now.remove(id)) id,
        ];
        hasMoved |= now.any(known.contains);
        fresh[status] = [...now, ...kept];
      }
      if (hasMoved) _moves++;
    }
    _key = key;
    _ids = fresh;
    return [
      for (final MapEntry(key: status, value: ids) in fresh.entries)
        if (ids.isNotEmpty)
          (status: status, entries: [for (final id in ids) byId[id]!]),
    ];
  }

  /// Takes the next order as it comes.
  void forget() => _key = null;
}
