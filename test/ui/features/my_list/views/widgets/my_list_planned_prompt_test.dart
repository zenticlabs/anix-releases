import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_planned_prompt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';
import '../../../../../helpers/sample_entries.dart';

void main() {
  testWidgets('suggests the best planned title and starts it', (tester) async {
    final started = <int>[];
    var openedPlanned = 0;
    final planned = [
      for (final id in [1, 2])
        statsEntry(
          id: id,
          title: 'Title $id',
          status: MediaListStatus.planning,
          score: 0,
        ),
    ];
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: MyListPlannedPrompt(
          suggestions: planned,
          onStart: (entry) => started.add(entry.id),
          onOpenDetails: (_) {},
          onOpenPlanned: () => openedPlanned++,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    // Suri stands on the bottom edge of the card, even with large text.
    expect(
      tester.getBottomLeft(find.byType(SuriIllustration)).dy,
      tester.getBottomLeft(find.byType(SolidBlock)).dy,
    );
    expect(find.text('How about Title 1?'), findsOneWidget);
    await tester.tap(find.text('Start'));
    expect(started, [1]);

    // Each tap on Suri shows the next one, then the whole planned list, then
    // starts over.
    Future<void> tapSuri() async {
      await tester.tap(find.byType(SuriIllustration));
      await tester.pumpAndSettle();
    }

    await tapSuri();
    expect(find.text('How about Title 2?'), findsOneWidget);
    await tapSuri();
    expect(find.text('See all your planned titles'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('See'));
    expect(openedPlanned, 1);
    await tapSuri();
    expect(find.text('How about Title 1?'), findsOneWidget);

    // Throwing the card aside shows the next one; a short drag does not.
    await tester.drag(find.text('How about Title 1?'), const Offset(-250, 0));
    await tester.pumpAndSettle();
    expect(find.text('How about Title 2?'), findsOneWidget);
    await tester.drag(find.text('How about Title 2?'), const Offset(20, 0));
    await tester.pumpAndSettle();
    expect(find.text('How about Title 2?'), findsOneWidget);
  });

  testWidgets('shows once that the card can be thrown aside', (tester) async {
    var learned = 0;
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      wrapCardForTest(
        // Below the screen at first: the hint waits to be seen.
        child: SizedBox(
          height: 700,
          child: ListView(
            controller: scroll,
            children: [
              const SizedBox(height: 900),
              MyListPlannedPrompt(
                suggestions: [
                  statsEntry(
                    id: 1,
                    title: 'Title 1',
                    status: MediaListStatus.planning,
                    score: 0,
                  ),
                ],
                onStart: (_) {},
                onOpenDetails: (_) {},
                onOpenPlanned: () {},
                showSwipeHint: true,
                onSwipeLearned: () => learned++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(learned, 0);
    scroll.jumpTo(800);
    await tester.pump();
    // A moment after it shows, the card moves aside a little and back.
    final rest = tester.getTopLeft(find.byType(SolidBlock)).dx;
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.getTopLeft(find.byType(SolidBlock)).dx, lessThan(rest - 20));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(SolidBlock)).dx, rest);
    expect(learned, 1);
  });
}
