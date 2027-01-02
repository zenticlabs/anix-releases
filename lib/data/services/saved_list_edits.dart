/// Edits to a saved `MediaListCollection` answer, as AniList returned it.
library;

import 'package:anix/data/services/saved_response_store.dart';

List<Map<String, dynamic>> _listsOf(Map<String, dynamic> data) {
  final collection = data['MediaListCollection'];
  final lists = collection is Map<String, dynamic> ? collection['lists'] : null;
  return lists is List<dynamic>
      ? lists.whereType<Map<String, dynamic>>().toList()
      : [];
}

List<Map<String, dynamic>> _entriesOf(Map<String, dynamic> list) {
  final entries = list['entries'];
  return entries is List<dynamic>
      ? entries.whereType<Map<String, dynamic>>().toList()
      : [];
}

Map<String, dynamic> _withLists(
  Map<String, dynamic> data,
  List<Map<String, dynamic>> lists,
) => {
  ...data,
  'MediaListCollection': {'lists': lists},
};

/// The media type of a saved list, read from its first entry.
Object? _typeOf(List<Map<String, dynamic>> lists) {
  for (final entry in lists.expand(_entriesOf)) {
    final media = entry['media'];
    if (media is Map<String, dynamic>) return media['type'];
  }
  return null;
}

/// Puts the saved [entry] in place of its older self, or adds it. Leaves the
/// lists of the other type alone.
SavedResponseEdit savedListWith(Map<String, dynamic> entry) =>
    (data) => _with(data, entry);

/// Takes out the entry [entryId].
SavedResponseEdit savedListWithout(int entryId) =>
    (data) => _without(data, entryId);

Map<String, dynamic> _with(
  Map<String, dynamic> data,
  Map<String, dynamic> entry,
) {
  final media = entry['media'];
  final lists = _listsOf(data);
  if (media is! Map<String, dynamic> || media['type'] != _typeOf(lists)) {
    return data;
  }
  final mediaId = entry['mediaId'];
  final isNew = !lists.expand(_entriesOf).any((e) => e['mediaId'] == mediaId);
  final edited = [
    for (final list in lists)
      {
        ...list,
        'entries': [
          for (final old in _entriesOf(list))
            old['mediaId'] == mediaId ? {...old, ...entry} : old,
        ],
      },
  ];
  return _withLists(data, [
    ...edited,
    if (isNew)
      {
        'isCustomList': false,
        'entries': [entry],
      },
  ]);
}

Map<String, dynamic> _without(Map<String, dynamic> data, int entryId) {
  final lists = _listsOf(data);
  if (!lists.expand(_entriesOf).any((entry) => entry['id'] == entryId)) {
    return data;
  }
  return _withLists(data, [
    for (final list in lists)
      {
        ...list,
        'entries': [
          for (final entry in _entriesOf(list))
            if (entry['id'] != entryId) entry,
        ],
      },
  ]);
}
