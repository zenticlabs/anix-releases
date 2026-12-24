import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_following_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('says how it goes, and how far only halfway through', (
    tester,
  ) async {
    FollowingMediaEntry entry(String name, String status, int score) =>
        FollowingMediaEntry.fromJson({
          'id': 1,
          'status': status,
          'progress': 12,
          'score': score,
          'user': {
            'id': 1,
            'name': name,
            'mediaListOptions': {'scoreFormat': 'POINT_100'},
          },
        });
    final opened = <String>[];
    await tester.pumpWidget(
      wrapScrollableCard(
        textScale: 1.6,
        MediaDetailFollowingSection(
          media: const Media(
            id: 1,
            type: MediaType.anime,
            title: MediaTitle(userPreferred: 'Frieren'),
          ),
          entries: [
            entry('Done', 'COMPLETED', 98),
            entry('A_name_as_long_as_they_come', 'CURRENT', 0),
          ],
          accent: Colors.orange,
          onOpenUser: opened.add,
        ),
      ),
    );
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('9.8'), findsOneWidget);
    expect(find.textContaining('12'), findsOneWidget);
    await tester.tap(find.text('Done'));
    expect(opened, ['Done']);
    expect(tester.takeException(), isNull);
  });
}
