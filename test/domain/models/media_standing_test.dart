import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/adult_titles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final json = <String, dynamic>{
    'id': 1,
    'popularity': 500,
    'favourites': 20,
    'tags': [
      {'name': 'Elf', 'rank': 91},
      {'name': 'Travel', 'rank': 96, 'isAdult': false},
      {'name': 'Time Skip', 'rank': 82, 'isMediaSpoiler': true},
      {'name': 'Tragedy', 'rank': 60, 'isGeneralSpoiler': true},
      {'name': 'Explicit', 'rank': 50, 'isAdult': true},
      {'rank': 10},
    ],
    'rankings': [
      {
        'rank': 3,
        'type': 'RATED',
        'allTime': false,
        'season': 'FALL',
        'year': 2023,
      },
      {'rank': 2, 'type': 'RATED', 'allTime': false, 'year': 2023},
      {'rank': 1, 'type': 'RATED', 'allTime': true},
      {'rank': 9, 'type': 'POPULAR', 'allTime': false, 'year': 2023},
      {'rank': 0, 'type': 'POPULAR', 'allTime': true},
    ],
    'stats': {
      'scoreDistribution': [
        {'score': 90, 'amount': 7},
        {'score': 100, 'amount': 3},
      ],
      'statusDistribution': [
        {'status': 'PLANNING', 'amount': 4},
        {'status': 'COMPLETED', 'amount': 6},
        {'status': 'DROPPED', 'amount': 0},
      ],
    },
  };

  test('tags come best fitting first, spoilers marked', () {
    final tags = Media.fromJson(json).tags;
    expect(
      [for (final tag in tags) tag.name],
      ['Travel', 'Elf', 'Time Skip', 'Tragedy', 'Explicit'],
    );
    expect(
      [
        for (final tag in tags)
          if (tag.isSpoiler) tag.name,
      ],
      ['Time Skip', 'Tragedy'],
    );
  });

  test('adult tags go with the adult titles', () {
    final media = Media.fromJson(withoutAdultTitles({'Media': json})['Media']);
    expect([
      for (final tag in media.tags) tag.name,
    ], isNot(contains('Explicit')));
    expect(media.tags, hasLength(4));
  });

  test('the best place is the one over the widest period', () {
    final standing = Media.fromJson(json).standing;
    expect(standing.best(byScore: true)?.rank, 1);
    expect(standing.best(byScore: false)?.rank, 9);
    expect(standing.rankings.last.period, (
      season: MediaSeason.fall,
      year: 2023,
    ));
  });

  test('scores fill the ten steps and statuses follow the app order', () {
    final standing = Media.fromJson(json).standing;
    expect(standing.scores, hasLength(10));
    expect(standing.scores.first, (score: 100, count: 3));
    expect(standing.scores.last, (score: 10, count: 0));
    expect(standing.statuses, [
      (status: 'COMPLETED', count: 6),
      (status: 'PLANNING', count: 4),
    ]);
  });

  test('a title nobody has is empty', () {
    expect(Media.fromJson({'id': 1}).standing.isEmpty, isTrue);
  });
}
