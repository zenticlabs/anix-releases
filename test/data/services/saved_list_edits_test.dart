import 'package:anix/data/services/saved_list_edits.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _entry(int id, int progress, {String type = 'ANIME'}) => {
  'id': id,
  'mediaId': id * 10,
  'progress': progress,
  'media': {'id': id * 10, 'type': type},
};

void main() {
  final data = <String, dynamic>{
    'MediaListCollection': {
      'lists': [
        {
          'isCustomList': false,
          'entries': [_entry(1, 3), _entry(2, 5)],
        },
      ],
    },
  };

  Map<int, int> progressOf(Map<String, dynamic> saved) {
    final collection = saved['MediaListCollection'] as Map<String, dynamic>;
    return {
      for (final list in collection['lists'] as List<dynamic>)
        for (final entry in (list as Map<String, dynamic>)['entries'] as List)
          (entry as Map<String, dynamic>)['id'] as int:
              entry['progress'] as int,
    };
  }

  test('an edit replaces its entry, a new one is added', () {
    expect(progressOf(savedListWith(_entry(1, 4))(data)), {1: 4, 2: 5});
    expect(progressOf(savedListWith(_entry(3, 1))(data)), {1: 3, 2: 5, 3: 1});
  });

  test('an entry of the other type leaves the list alone', () {
    expect(savedListWith(_entry(3, 1, type: 'MANGA'))(data), same(data));
  });

  test('a removed entry leaves', () {
    expect(progressOf(savedListWithout(1)(data)), {2: 5});
    expect(savedListWithout(9)(data), same(data));
  });
}
