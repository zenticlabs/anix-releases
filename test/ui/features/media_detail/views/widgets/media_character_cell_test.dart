import 'package:anix/domain/models/media_credits.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_character_cell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('the face opens who voices, the rest the character', (
    tester,
  ) async {
    final opened = <String>[];
    await tester.pumpWidget(
      wrapCardForTest(
        child: Center(
          child: SizedBox(
            width: 112,
            child: MediaCharacterCell(
              character: const MediaCharacter(
                id: 1,
                name: 'Frieren',
                role: 'MAIN',
              ),
              voice: const MediaVoice(
                id: 2,
                name: 'Atsumi Tanezaki',
                language: 'Japanese',
              ),
              onTap: () => opened.add('character'),
              onTapVoice: () => opened.add('voice'),
            ),
          ),
        ),
      ),
    );
    final face = tester.getRect(find.byType(MediaCover).last);
    // Its foot, below the picture, and just outside of its top left.
    await tester.tapAt(face.bottomCenter - const Offset(0, 2));
    await tester.tapAt(face.topLeft - const Offset(4, 4));
    await tester.tapAt(tester.getRect(find.byType(MediaCover).first).center);
    await tester.tap(find.text('Frieren'));
    expect(opened, ['voice', 'voice', 'character', 'character']);
  });
}
