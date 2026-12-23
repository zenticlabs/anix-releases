import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/one_per_series.dart';
import 'package:flutter_test/flutter_test.dart';

Media _titled(String title) => Media(
  id: title.hashCode,
  type: MediaType.anime,
  title: MediaTitle(userPreferred: title),
);

void main() {
  test('keeps the first title of each series and none of the excluded one', () {
    final kept = onePerSeries([
      for (final title in [
        'Mob Psycho 100 III',
        'One-Punch Man',
        'The Disastrous Life of Saiki K.',
        'One-Punch Man Season 2',
        'Overlord II',
        'Overlord III',
        'Frieren: Beyond Journey’s End',
        'Re:ZERO',
        'Monster',
        'Monster Musume',
        'Haikyu!! 2nd Season',
        'Haikyu!!',
      ])
        _titled(title),
    ], except: _titled('Mob Psycho 100 II'));
    expect(kept.map((media) => media.title.userPreferred), [
      'One-Punch Man',
      'The Disastrous Life of Saiki K.',
      'Overlord II',
      'Frieren: Beyond Journey’s End',
      'Re:ZERO',
      'Monster',
      'Monster Musume',
      'Haikyu!! 2nd Season',
    ]);
  });
}
