import 'package:anix/domain/models/media_list_entry.dart';

/// Holds the titles of a list where they are while it is on screen: marking an
/// episode makes a title the last one changed, or caught up, and it would run
/// from under the finger. The order is taken anew when the list opens again.
class ListOrderKeeper {
  Object? _key;
  List<int> _ids = const [];

  /// Takes the next order as it comes.
  void forget() => _key = null;

  /// [entries], given in any order, where they are held for [key]; null when
  /// that takes [arrange], for an order due or a title that is new here.
  List<MediaListEntry>? refresh(
    Object key,
    Iterable<MediaListEntry> entries, {
    Iterable<MediaListEntry> leaving = const [],
  }) {
    if (key != _key) return null;
    final byId = {
      for (final entry in entries) entry.mediaId: entry,
      for (final entry in leaving) entry.mediaId: entry,
    };
    final held = [for (final id in _ids) ?byId.remove(id)];
    if (byId.isNotEmpty) return null;
    if (held.length != _ids.length) {
      _ids = [for (final entry in held) entry.mediaId];
    }
    return held;
  }

  /// [fresh] in the order held for [key]. What is [leaving] still shows in its
  /// place though it is no longer in [fresh]; what is new goes after the title
  /// it follows there. A new order opens with [firstId], when it is there.
  List<MediaListEntry> arrange(
    Object key,
    List<MediaListEntry> fresh, {
    Iterable<MediaListEntry> leaving = const [],
    int? firstId,
  }) {
    final byId = {
      for (final entry in fresh) entry.mediaId: entry,
      for (final entry in leaving) entry.mediaId: entry,
    };
    if (key != _key) {
      _key = key;
      _ids = [
        if (byId.containsKey(firstId)) firstId!,
        for (final entry in fresh)
          if (entry.mediaId != firstId) entry.mediaId,
      ];
    } else {
      final kept = [
        for (final id in _ids)
          if (byId.containsKey(id)) id,
      ];
      final known = kept.toSet();
      for (final (i, entry) in fresh.indexed) {
        if (!known.add(entry.mediaId)) continue;
        kept.insert(
          i == 0 ? 0 : kept.indexOf(fresh[i - 1].mediaId) + 1,
          entry.mediaId,
        );
      }
      _ids = kept;
    }
    return [for (final id in _ids) byId[id]!];
  }
}
