import 'package:anix/domain/utils/adult_titles.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _title(int id, {bool adult = false}) => {
  'id': id,
  'isAdult': adult,
};

void main() {
  test('drops adult titles and the items about one, at any depth', () {
    final data = <String, dynamic>{
      'Page': {
        'pageInfo': {'hasNextPage': true},
        'media': [_title(1), _title(2, adult: true)],
        'activities': [
          {'id': 10, 'media': _title(1)},
          {'id': 11, 'media': _title(2, adult: true)},
          {'id': 12, 'text': 'hi'},
        ],
      },
      'User': {
        'favourites': {
          'anime': {
            'nodes': [_title(3, adult: true), _title(4)],
          },
        },
      },
    };
    expect(withoutAdultTitles(data), {
      'Page': {
        'pageInfo': {'hasNextPage': true},
        'media': [_title(1)],
        'activities': [
          {'id': 10, 'media': _title(1)},
          {'id': 12, 'text': 'hi'},
        ],
      },
      'User': {
        'favourites': {
          'anime': {
            'nodes': [_title(4)],
          },
        },
      },
    });
  });

  test('keeps an adult title asked for, without its adult relations', () {
    final data = <String, dynamic>{
      'Media': {
        ..._title(1, adult: true),
        'genres': ['Drama'],
        'relations': {
          'edges': [
            {'relationType': 'SEQUEL', 'node': _title(2, adult: true)},
            {'relationType': 'PREQUEL', 'node': _title(3)},
          ],
        },
        'recommendations': {
          'nodes': [
            {'mediaRecommendation': _title(4, adult: true)},
            {'mediaRecommendation': null},
          ],
        },
      },
    };
    final media = withoutAdultTitles(data)['Media'] as Map<String, dynamic>;
    expect(media['id'], 1);
    expect(media['genres'], ['Drama']);
    expect(media['relations'], {
      'edges': [
        {'relationType': 'PREQUEL', 'node': _title(3)},
      ],
    });
    expect(media['recommendations'], {
      'nodes': [
        {'mediaRecommendation': null},
      ],
    });
  });

  test('withoutAdultArt keeps the title but not its pictures', () {
    expect(
      withoutAdultArt({
        'entries': [
          for (final adult in [true, false])
            {
              'progress': 3,
              'media': {
                ..._title(1, adult: adult),
                'coverImage': 'c',
                'description': 'd',
              },
            },
        ],
      }),
      {
        'entries': [
          {'progress': 3, 'media': _title(1, adult: true)},
          {
            'progress': 3,
            'media': {..._title(1), 'coverImage': 'c', 'description': 'd'},
          },
        ],
      },
    );
  });
}
