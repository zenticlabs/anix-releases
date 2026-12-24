import 'package:anix/domain/models/media_credits.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('studios: the main one, the other studios, then who paid', () {
    Map<String, dynamic> edge(
      int id, {
      bool main = false,
      bool animates = false,
    }) => {
      'isMain': main,
      'node': {'id': id, 'name': 'S$id', 'isAnimationStudio': animates},
    };
    final studios = MediaStudio.listFromJson({
      'edges': [
        edge(1),
        edge(2, animates: true),
        edge(3, main: true, animates: true),
        <String, dynamic>{},
      ],
    });
    expect([for (final studio in studios) studio.id], [3, 2, 1]);
    expect(studios.first.isMain, isTrue);
  });

  test('voices by language, the most voiced first', () {
    MediaCharacter voicedIn(List<String> languages) =>
        MediaCharacter.fromEdgeJson({
          'role': 'MAIN',
          'node': {'id': 1},
          'voiceActors': [
            for (final (index, language) in languages.indexed)
              {'id': index + 1, 'languageV2': language},
          ],
        });
    final characters = [
      voicedIn(['English', 'Japanese']),
      voicedIn(['Japanese', 'Japanese']),
    ];
    expect(MediaCharacter.voiceLanguages(characters), ['Japanese', 'English']);
    expect(characters.first.voiceIn('English')?.id, 1);
    expect(characters.last.voiceIn('English'), isNull);
  });

  test('tells authors from the rest of the staff', () {
    bool isAuthor(String role) =>
        MediaStaffMember(id: 1, name: '', role: role).isAuthor;
    expect(isAuthor('Story'), isTrue);
    expect(isAuthor('Art (Vol 1-3)'), isTrue);
    expect(isAuthor('Story & Art'), isTrue);
    expect(isAuthor('Art Assistant'), isFalse);
    expect(isAuthor('Translator (English)'), isFalse);
  });
}
