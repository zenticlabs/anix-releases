import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/features/discover/views/widgets/airing_calendar_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  AiringScheduleItem airingIn(Duration time) => AiringScheduleItem(
    media: Media.fromJson(const {
      'id': 1,
      'type': 'ANIME',
      'title': {'userPreferred': 'Red River'},
    }),
    episodeInfo: AiringEpisode(
      episode: 24,
      airingAt: DateTime.now().add(time).millisecondsSinceEpoch ~/ 1000,
    ),
  );

  testWidgets('shows the time left, or that the episode is out', (
    tester,
  ) async {
    final upcoming = airingIn(const Duration(hours: 2, minutes: 10));
    await tester.pumpWidget(
      wrapScrollableCard(
        textScale: 1.6,
        Column(
          children: [
            AiringCalendarRow(item: upcoming, inMyList: true, onTap: () {}),
            AiringCalendarRow(
              item: airingIn(const Duration(hours: -1)),
              inMyList: false,
              showTime: false,
              onTap: () {},
            ),
          ],
        ),
      ),
    );

    expect(find.text(AiringCalendarRow.timeOf(upcoming)), findsOneWidget);
    expect(find.textContaining('Ep. 24 · in 2h'), findsOneWidget);
    expect(find.textContaining('On your list'), findsOneWidget);
    expect(find.text('Ep. 24 · out now'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
