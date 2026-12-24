import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_link.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_streaming_links.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('opens a site, on one row that survives large text', (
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
          onOpenUrl: opened.add,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Where to read'), findsOneWidget);
    expect(
      tester.getRect(find.textContaining('name 9')).top,
      tester.getRect(find.textContaining('name 1')).top,
    );
    // The same words twice say what sets them apart; a name alone is enough.
    expect(find.textContaining('about the channel'), findsNothing);

    await tester.ensureVisible(find.textContaining('name 2'));
    await tester.tap(find.textContaining('name 2'));
    expect(opened, ['https://example.com/2']);
  });

  testWidgets('tells two channels of one service apart', (tester) async {
    MediaLink youtube(String channel) => MediaLink(
      url: 'https://example.com/$channel',
      site: 'YouTube',
      note: channel,
    );
    await tester.pumpWidget(
      wrapScrollableCard(
        MediaDetailStreamingLinks(
          media: Media(
            id: 1,
            type: MediaType.anime,
            title: const MediaTitle(userPreferred: 'Frieren'),
            streamingLinks: [youtube('Muse Asia'), youtube('Ani-One')],
          ),
          onOpenUrl: (_) {},
        ),
      ),
    );
    expect(find.textContaining('Muse Asia'), findsOneWidget);
    expect(find.textContaining('Ani-One'), findsOneWidget);
  });
}
