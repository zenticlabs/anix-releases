import 'package:anix/ui/features/media_detail/views/widgets/media_detail_makers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('the ones that fit, then the rest when asked', (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(
      wrapCardForTest(
        child: MediaDetailMakers(
          title: 'Studio and producers',
          accent: Colors.orange,
          makers: [
            for (final name in [
              'MADHOUSE',
              'Aniplex',
              'Dentsu',
              'Shogakukan-Shueisha Productions',
              'Nippon Television Network',
              'TOHO animation',
            ])
              (
                name: name,
                isMain: name == 'MADHOUSE',
                onTap: () => opened.add(name),
              ),
          ],
        ),
      ),
    );
    final more = find.textContaining('+');
    expect(
      tester.getRect(more).center.dy,
      tester.getRect(find.text('MADHOUSE')).center.dy,
    );
    expect(find.text('TOHO animation'), findsNothing);
    await tester.tap(more);
    await tester.pump();
    expect(more, findsNothing);
    await tester.tap(find.text('TOHO animation'));
    expect(opened, ['TOHO animation']);
  });
}
