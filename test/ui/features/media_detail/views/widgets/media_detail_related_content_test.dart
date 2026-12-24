import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_related_content.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('a tapped relation opens', (tester) async {
    final opened = <int>[];
    await tester.pumpWidget(
      wrapCardForTest(
        child: MediaDetailRelatedContent(
          media: Media.fromJson(const {
            'id': 1,
            'relations': {
              'edges': [
                {
                  'relationType': 'SEQUEL',
                  'node': {
                    'id': 40,
                    'title': {'userPreferred': 'Season 2'},
                  },
                },
              ],
            },
          }),
          onOpenMedia: (media) => opened.add(media.id),
        ),
      ),
    );
    await tester.tap(find.text('Season 2'));
    expect(opened, [40]);
  });
}
