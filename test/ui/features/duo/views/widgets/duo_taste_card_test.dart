import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_taste_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('reads the tapped genre for both people', (tester) async {
    await tester.pumpWidget(
      wrapScrollableCard(
        textScale: 1.6,
        const DuoTasteCard(
          comparison: DuoComparison(
            me: UserProfile(id: 1, name: 'me'),
            friend: UserProfile(id: 2, name: 'alice'),
            shared: [],
            onlyMe: [],
            onlyFriend: [],
            compatibilityPercent: 50,
            genreShares: [
              DuoGenreShare(genre: 'Action', mine: 0.5, friend: 0.8),
              DuoGenreShare(genre: 'Fantasy', mine: 0.5, friend: 0.6),
              DuoGenreShare(genre: 'Supernatural', mine: 0.4, friend: 0.4),
              DuoGenreShare(genre: 'Comedy', mine: 0.4, friend: 0.35),
              DuoGenreShare(genre: 'Romance', mine: 0.43, friend: 0.22),
            ],
          ),
        ),
      ),
    );

    expect(find.text("More present in alice's list"), findsOneWidget);
    await tester.tap(find.text('Romance'));
    await tester.pump();
    expect(find.text('More present in your list'), findsOneWidget);
    expect(find.text('43%'), findsOneWidget);
    expect(find.text('22%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
