import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_related_content.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('a tapped character or person opens', (tester) async {
    final opened = <int>[];
    await tester.pumpWidget(
      wrapCardForTest(
        child: MediaDetailRelatedContent(
          media: Media.fromJson(const {
            'id': 1,
            'characters': {
              'edges': [
                {
                  'node': {
                    'id': 40,
                    'name': {'full': 'Luffy'},
                  },
                },
              ],
            },
            'staff': {
              'edges': [
                {
                  'role': 'Original Creator',
                  'node': {
                    'id': 96881,
                    'name': {'full': 'Oda'},
                  },
                },
              ],
            },
          }),
          onOpenMedia: (_) {},
          onOpenCharacter: (character) => opened.add(character.id),
          onOpenStaff: (person) => opened.add(person.id),
        ),
      ),
    );
    await tester.tap(find.text('Luffy'));
    await tester.tap(find.text('Oda'));
    expect(opened, [40, 96881]);
  });
}
