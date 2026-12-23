import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/season_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SeasonNumber? read(String title, {String? base}) => SeasonNumbers.of(
    MediaTitle(userPreferred: title),
    base: base == null ? null : MediaTitle(userPreferred: base),
  );

  test('reads a season written plainly, and its part', () {
    expect(read('Frieren Season 2'), (season: 2, part: null));
    expect(read('Oshi no Ko 3rd Season'), (season: 3, part: null));
    expect(read('Tensura Second Season'), (season: 2, part: null));
    expect(read('Shingeki no Kyojin Season 3 Part 2'), (season: 3, part: 2));
  });

  test('a trailing number counts only after the base title', () {
    expect(read('Overlord IV', base: 'Overlord'), (season: 4, part: null));
    expect(read('Mob Psycho 100 II', base: 'Mob Psycho 100'), (
      season: 2,
      part: null,
    ));
    expect(read('Final Fantasy VII'), isNull);
    expect(read('Mob Psycho 100', base: 'Mob Psycho'), isNull);
    expect(read('Steins;Gate 0', base: 'Steins;Gate'), isNull);
  });

  test('an arc with its own name has no number', () {
    expect(read('Dragon Ball Z', base: 'Dragon Ball'), isNull);
    expect(read('Shingeki no Kyojin: The Final Season'), isNull);
  });
}
