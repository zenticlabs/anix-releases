import 'package:anix/domain/models/trending_title.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps the characters that have a picture, in order', () {
    final title = TrendingTitle.fromJson(const {
      'id': 1,
      'characters': {
        'nodes': [
          {
            'image': {'large': 'https://img/a.jpg'},
          },
          {
            'image': {'large': 'https://img/large/default.jpg'},
          },
          {'image': null},
          {
            'image': {'medium': 'https://img/b.jpg'},
          },
        ],
      },
    });
    expect(title.media.id, 1);
    expect(title.faces, ['https://img/a.jpg', 'https://img/b.jpg']);
  });

  test('has no faces when the characters are missing', () {
    expect(TrendingTitle.fromJson(const {'id': 1}).faces, isEmpty);
  });
}
