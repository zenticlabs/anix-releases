import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Media.fromJson parses metadata and cleans HTML description', () {
    final media = Media.fromJson({
      'id': 16498,
      'type': 'ANIME',
      'format': 'TV',
      'status': 'FINISHED',
      'episodes': 25,
      'averageScore': 85,
      'genres': ['Action', 'Drama'],
      'description':
          'Line 1<br><br><b>Line 2</b> &amp; 5 < 10 and 20 > 15 &rsquo;ok',
      'title': {
        'userPreferred': 'Shingeki no Kyojin',
        'romaji': 'Shingeki no Kyojin',
        'english': 'Attack on Titan',
      },
      'coverImage': {
        'extraLarge': 'https://example.com/cover.jpg',
        'color': '#e4a15d',
      },
    });

    expect(media.id, 16498);
    expect(media.totalUnits, 25);
    expect(media.cleanDescription, "Line 1\n\nLine 2 & 5 < 10 and 20 > 15 'ok");
    expect(media.formatLabel(ptL10n), 'TV');
    expect(media.statusLabel(ptL10n), 'Finalizado');
  });

  test('relations put the original work and the next parts first', () {
    MediaRelation relation(int id, String type, String name) => MediaRelation(
      relationType: type,
      media: Media.fromJson({
        'id': id,
        'title': {'userPreferred': name},
      }),
    );
    final sorted = MediaRelation.sorted([
      relation(1, 'CHARACTER', 'Toriko'),
      relation(2, 'SIDE_STORY', 'Special A'),
      relation(3, 'SIDE_STORY', 'Special B'),
      relation(4, 'NEW_TYPE', 'Unknown'),
      relation(5, 'SOURCE', 'Loguetown'),
      relation(6, 'SOURCE', 'One Piece'),
      relation(7, 'PREQUEL', 'Monsters'),
      relation(8, 'SEQUEL', 'Next'),
    ], const MediaTitle(userPreferred: 'ONE PIECE'));
    expect(sorted.map((r) => r.media.id), [6, 5, 8, 7, 2, 3, 1, 4]);
  });
}

final AppLocalizations ptL10n = lookupAppLocalizations(const Locale('pt'));
