import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_link.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_streaming_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('opens a site, hides a long tail and survives large text', (
    tester,
  ) async {
    final opened = <String>[];
    await tester.pumpWidget(
      wrapScrollableCard(
        textScale: 1.6,
        width: 320,
        MediaDetailStreamingLinks(
          media: Media(
            id: 1,
            type: MediaType.manga,
            title: const MediaTitle(userPreferred: 'Berserk'),
            streamingLinks: [
              for (var i = 1; i <= 9; i++)
                MediaLink(
                  url: 'https://example.com/$i',
                  site: 'A site with quite a long name $i',
                  note: 'And a long note about the channel it is in',
                  language: 'Japanese',
                ),
            ],
          ),
          accent: Colors.blue,
          onOpenUrl: opened.add,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Where to read'), findsOneWidget);
    expect(find.textContaining('name 9'), findsNothing);

    await tester.tap(find.textContaining('name 2'));
    expect(opened, ['https://example.com/2']);

    await tester.ensureVisible(find.text('See all (9)'));
    await tester.tap(find.text('See all (9)'));
    await tester.pump();
    expect(find.textContaining('name 9'), findsOneWidget);
  });
}
