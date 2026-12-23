import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/domain/utils/series_grouping.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_tracking_card.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';
import '../../../../../helpers/series_samples.dart';

void main() {
  final group = SeriesGrouping.group(apothecaryList(), apothecaryLinks())[1]!;

  Future<void> pump(
    WidgetTester tester, {
    SeriesGroup? of,
    double textScale = 1,
    VoidCallback? onTap,
  }) => tester.pumpWidget(
    wrapCardForTest(
      textScale: textScale,
      child: SeriesCard(group: of ?? group, onTap: onTap ?? () {}),
    ),
  );

  testWidgets('survives large text and opens on tap', (tester) async {
    var taps = 0;
    await pump(tester, textScale: 1.6, onTap: () => taps++);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('The Apothecary Diaries'));
    expect(taps, 1);
  });

  testWidgets('sliding over the spines opens a season, then it closes', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('3 of 4 titles • 2023–2026'), findsOneWidget);
    expect(find.text('Watched in Dec 2026'), findsOneWidget);
    final card = tester.getTopLeft(find.byType(SeriesCard));
    await tester.timedDragFrom(
      card + const Offset(10, 50),
      const Offset(75, 0),
      const Duration(milliseconds: 300),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Season 3'), findsOneWidget);
    expect(find.text('12 episodes • 2026'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('The Apothecary Diaries'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long series shows four covers and says how many there are', (
    tester,
  ) async {
    final titles = [
      for (var i = 1; i <= 9; i++) seriesMedia(i, 'Arc $i', year: 2000 + i),
    ];
    final long = SeriesGrouping.group(
      [for (final media in titles) seriesEntry(media, score: 8)],
      SeriesLinks(
        pairs: [for (var i = 1; i < 9; i++) (i, i + 1)],
        asked: const {},
      ),
    )[1]!;
    await pump(tester, of: long, textScale: 1.6);
    expect(find.byType(MediaCover), findsNWidgets(4));
    expect(find.text('9 titles • 2001–2009'), findsOneWidget);
    final card = tester.getTopLeft(find.byType(SeriesCard));
    await tester.timedDragFrom(
      card + const Offset(5, 50),
      const Offset(82, 0),
      const Duration(milliseconds: 300),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Arc 9'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('says how much of what is out was seen', (tester) async {
    SeriesGroup of(Media third) => SeriesGrouping.group(
      [
        seriesEntry(apothecary[0], score: 9),
        seriesEntry(apothecary[1], score: 9.5),
      ],
      SeriesLinks(
        pairs: const [(1, 2), (2, 3)],
        asked: const {},
        linked: {3: third},
      ),
    )[1]!;
    await pump(tester, of: of(apothecary[2]));
    expect(find.text('2 of 3 seasons • 2023–2025'), findsOneWidget);
    await pump(tester, of: of(seriesMedia(3, 'The Film', format: 'MOVIE')));
    expect(find.text('2 of 3 titles • 2023–2025'), findsOneWidget);
    // Nothing to see yet.
    await pump(
      tester,
      of: of(seriesMedia(3, 'Season 3', status: 'NOT_YET_RELEASED')),
    );
    expect(find.text('2 seasons • 2023–2025'), findsOneWidget);
  });

  testWidgets('its text starts where a single title\'s does', (tester) async {
    await tester.pumpWidget(
      wrapCardForTest(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SeriesCard(group: group, onTap: () {}),
            EntryTrackingCard(
              entry: apothecaryList()[2],
              onTap: () {},
              onEdit: () {},
              onQuickPlusOne: () {},
              onStart: () {},
            ),
          ],
        ),
      ),
    );
    final series = find.text('The Apothecary Diaries');
    final single = find.text('Cowboy Bebop');
    expect(tester.getTopLeft(series).dx, tester.getTopLeft(single).dx);
    expect(
      tester.getSize(find.byType(SeriesCard)),
      tester.getSize(find.byType(EntryTrackingCard)),
    );
  });
}
