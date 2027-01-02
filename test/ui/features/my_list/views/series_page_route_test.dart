import 'package:anix/domain/utils/series_grouping.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/series_page_route.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_layer.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_pace.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_part_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump.dart';
import '../../../../helpers/series_samples.dart';

void main() {
  final group = SeriesGrouping.group(apothecaryList(), apothecaryLinks())[1]!;

  Future<void> open(
    WidgetTester tester, {
    bool animated = true,
    SeriesPace pace = SeriesPace.full,
  }) async {
    await tester.pumpWidget(
      wrapCardForTest(
        child: SeriesSpots(
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                SeriesPageRoute(
                  group: group,
                  from: SeriesSpots.maybeOf(context),
                  animated: animated,
                  pace: pace,
                  builder: (context) => Material(
                    child: ListView(
                      children: [
                        for (final (i, part) in group.parts.indexed)
                          SeriesPartRow(
                            part: part,
                            order: i + 1,
                            isFavorite: false,
                            onTap: () {},
                            onOpenDetails: () {},
                            onPlan: () {},
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              child: Row(
                children: [
                  for (final part in group.completed)
                    SeriesSpot(
                      id: part.media.id,
                      child: const SizedBox(width: 20, height: 90),
                    ),
                  const Text('open'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump();
  }

  /// The covers in the air: the ones over the page, outside its rows.
  Finder inFlight() =>
      find.byWidgetPredicate((widget) => widget is MediaCover && !widget.hero);

  testWidgets('the completed covers fly to their rows, then back', (
    tester,
  ) async {
    await open(tester);
    await tester.pump(const Duration(milliseconds: 100));
    // The film isn't on the list, so its row only fades in.
    expect(inFlight(), findsNWidgets(3));
    await tester.pumpAndSettle();
    expect(inFlight(), findsNothing);
    expect(find.byType(SeriesPartRow), findsNWidgets(4));

    Navigator.of(tester.element(find.byType(SeriesPartRow).first)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(inFlight(), findsWidgets);
    await tester.pumpAndSettle();
    expect(find.byType(SeriesFlightLayer), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the brief opening is over in half the time, and so is leaving', (
    tester,
  ) async {
    for (final pace in [SeriesPace.full, SeriesPace.brief]) {
      await open(tester, pace: pace);
      await tester.pump(const Duration(milliseconds: 170));
      expect(inFlight(), findsNWidgets(3), reason: pace.name);
      await tester.pump(const Duration(milliseconds: 190));
      expect(
        inFlight(),
        pace == SeriesPace.brief ? findsNothing : findsWidgets,
      );
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(SeriesPartRow).first)).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      await tester.pump();
      expect(find.byType(SeriesFlightLayer), findsNothing, reason: pace.name);
    }
  });

  test('leaving moves from the first frame and slows down into the card', () {
    final flight = SeriesPace.leaving.flight(3);
    // The controller runs from 1 to 0.
    double moved(double from, double to) =>
        flight.transform(1 - from) - flight.transform(1 - to);
    expect(moved(0, 0.1), greaterThan(0.1));
    expect(moved(0.9, 1), lessThan(0.05));
  });

  testWidgets('a page left halfway goes back to the card', (tester) async {
    await open(tester);
    await tester.pump(const Duration(milliseconds: 200));
    Navigator.of(tester.element(find.byType(SeriesPartRow).first)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(SeriesFlightLayer), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with reduced motion the page is there at once', (tester) async {
    await open(tester, animated: false);
    expect(inFlight(), findsNothing);
    expect(find.text('Season 1').hitTestable(), findsOneWidget);
  });
}
