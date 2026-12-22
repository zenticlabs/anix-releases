import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/widgets/media_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

const _media = Media(
  id: 1,
  type: MediaType.anime,
  title: MediaTitle(userPreferred: 'Frieren'),
  averageScore: 84,
);

void main() {
  testWidgets('shows the score out of 10, not as a percentage', (tester) async {
    await tester.pumpWidget(
      wrapCardForTest(
        child: MediaPosterCard(media: _media, onTap: () {}),
      ),
    );

    expect(find.text('8.4'), findsOneWidget);
    expect(find.text('84%'), findsNothing);
  });

  testWidgets('a fact replaces the score', (tester) async {
    await tester.pumpWidget(
      wrapCardForTest(
        child: MediaPosterCard(media: _media, fact: 'Sequel', onTap: () {}),
      ),
    );

    expect(find.text('Sequel'), findsOneWidget);
    expect(find.text('8.4'), findsNothing);
  });
}
