import 'package:anix/domain/utils/json_reading.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads values of the expected type', () {
    final json = <String, dynamic>{
      'id': 7.0,
      'score': 8,
      'name': 'Suri',
      'isAdult': true,
      'media': <String, dynamic>{'id': 1},
      'genres': ['Action', 3, 'Drama'],
      'nodes': [
        <String, dynamic>{'id': 2},
        null,
        'x',
      ],
      'cover': <String, dynamic>{'medium': 'm.jpg'},
    };

    expect(json.integer('id'), 7);
    expect(json.decimal('score'), 8.0);
    expect(json.text('name'), 'Suri');
    expect(json.flag('isAdult'), isTrue);
    expect(json.object('media').integer('id'), 1);
    expect(json.texts('genres'), ['Action', 'Drama']);
    expect(json.objects('nodes').map((n) => n.integer('id')), [2]);
    expect(json.pictureUrl('cover'), 'm.jpg');
  });

  test('a missing value or one of another type is the default', () {
    for (final json in <Map<String, dynamic>>[
      {},
      {'x': const Object()},
    ]) {
      expect(json.integerOrNull('x'), isNull);
      expect(json.integer('x', 5), 5);
      expect(json.decimal('x'), 0);
      expect(json.textOrNull('x'), isNull);
      expect(json.text('x', '-'), '-');
      expect(json.flag('x', fallback: true), isTrue);
      expect(json.objectOrNull('x'), isNull);
      expect(json.object('x'), isEmpty);
      expect(json.objects('x'), isEmpty);
      expect(json.texts('x'), isEmpty);
      expect(json.pictureUrl('x'), isNull);
    }
  });
}
