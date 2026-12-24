import 'package:anix/ui/features/media_detail/views/widgets/media_detail_synopsis.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('offers more only when there is more', (tester) async {
    Future<void> pump(String text) => tester.pumpWidget(
      wrapScrollableCard(
        MediaDetailSynopsis(text: text, accent: Colors.orange),
      ),
    );
    await pump('The third season.');
    expect(find.text('Read more'), findsNothing);
    await pump('word ' * 200);
    await tester.tap(find.text('Read more'));
    await tester.pump();
    expect(find.text('Read more'), findsNothing);
  });
}
