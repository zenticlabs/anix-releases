import 'package:anix/domain/models/person_detail.dart';
import 'package:anix/ui/features/people/views/widgets/person_about.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('keeps spoilers covered and the rest a tap away', (tester) async {
    // As AniList writes them.
    final detail = CharacterDetail.fromJson({
      'id': 40,
      'description':
          '<p><strong>Fruit:</strong> Gomu Gomu<br />\n'
          "<span class='markdown_spoiler'><span>The true one</span></span></p>"
          '<p>He is the captain.</p><p>The end of it.</p>',
    });
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: SingleChildScrollView(
          child: PersonAbout(blocks: detail.about, onOpenUrl: (_) {}),
        ),
      ),
    );
    expect(find.textContaining('Gomu Gomu'), findsOneWidget);
    expect(find.textContaining('__'), findsNothing);
    expect(find.textContaining('The true one'), findsNothing);
    expect(find.textContaining('The end of it.'), findsNothing);

    await tester.tapOnText(find.textRange.ofSubstring('Spoiler'));
    await tester.pump();
    expect(find.textContaining('The true one'), findsOneWidget);

    await tester.tap(find.text('Read more'));
    await tester.pump();
    expect(find.textContaining('The end of it.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
