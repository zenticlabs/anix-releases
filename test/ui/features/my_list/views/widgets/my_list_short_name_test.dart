import 'package:anix/ui/features/my_list/views/widgets/my_list_short_name.dart';
import 'package:flutter_test/flutter_test.dart';

String _cut(String name, int length) =>
    MyListShortName.cut(name, (text) => text.length <= length);

void main() {
  test('a name that fits stays whole', () {
    expect(_cut('Overlord III', 20), 'Overlord III');
  });

  test('a long one loses whole words before its season', () {
    expect(
      _cut("Frieren: Beyond Journey's End Season 2", 26),
      'Frieren: Beyond… Season 2',
    );
    expect(_cut('Kaguya-sama: Love is War Part 2', 22), 'Kaguya-sama… Part 2');
  });

  test('without a season it loses its end', () {
    expect(_cut('The Apothecary Diaries Movie', 24), 'The Apothecary Diaries…');
  });

  test('its first word and its season always stay', () {
    expect(_cut('Kaguya-sama: Love is War II', 3), 'Kaguya-sama… II');
    expect(_cut('Supercalifragilistic', 3), 'Supercalifragilistic');
  });
}
