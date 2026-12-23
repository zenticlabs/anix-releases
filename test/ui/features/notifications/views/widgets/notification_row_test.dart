import 'package:anix/domain/models/notification_models.dart';
import 'package:anix/ui/features/notifications/views/widgets/notification_row.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('several episodes share a row that opens into each one', (
    tester,
  ) async {
    final items = [
      for (var episode = 5; episode >= 3; episode--)
        AppNotification.fromJson({
          'id': episode,
          'type': 'AIRING',
          'episode': episode,
          'createdAt': 1700000000 + episode,
          'media': {
            'id': 1,
            'type': 'ANIME',
            'title': {'userPreferred': 'Gintama'},
          },
        })!,
    ];
    AppNotification? tapped;
    await tester.pumpWidget(
      wrapScrollableCard(
        textScale: 1.6,
        NotificationRow(
          group: NotificationGroup(items),
          now: DateTime(2026),
          onTap: (n) => tapped = n,
        ),
      ),
    );

    final headline = find.textContaining('Episodes 3 to 5 of Gintama aired.');
    expect(headline, findsOneWidget);
    expect(find.text('Episode 4'), findsNothing);

    await tester.tap(headline);
    await tester.pumpAndSettle();
    expect(tapped, isNull);
    await tester.ensureVisible(find.text('Episode 4'));
    await tester.pump();
    await tester.tap(find.text('Episode 4'));
    expect(tapped?.episode, 4);
    expect(tester.takeException(), isNull);
  });
}
