import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_start_button.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_step_button.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_tracking_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';
import '../../../../../helpers/sample_entries.dart';

void main() {
  testWidgets('list cards step, start and fit at 1.6x', (tester) async {
    final tapped = <String>[];
    Widget card(MediaListEntry entry) => EntryTrackingCard(
      entry: entry,
      onTap: () => tapped.add('edit'),
      onEdit: () {},
      onQuickPlusOne: () => tapped.add('plus'),
      onStart: () => tapped.add('start'),
      onUndoPlusOne: entry.canStep ? () {} : null,
    );
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: SingleChildScrollView(
          child: Column(
            children: [
              card(sampleEntry(id: 1, progress: 1166, episodes: 1180)),
              card(
                sampleEntry(
                  id: 2,
                  status: MediaListStatus.planning,
                  progress: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final steps = find.byType(EntryStepButton);
    final starts = find.byType(EntryStartButton);
    expect(steps, findsOneWidget);
    expect(starts, findsOneWidget);
    for (final button in [steps.first, starts.first]) {
      final size = tester.getSize(button);
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    }
    // The ring stands in for the bar.
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.tap(steps.at(0));
    await tester.pumpAndSettle();
    expect(find.byIcon(AppIcons.check), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byIcon(AppIcons.check), findsNothing);

    await tester.ensureVisible(starts.first);
    await tester.tap(starts.first);
    expect(tapped, ['plus', 'start']);
  });

  testWidgets('a completed title says when it was finished', (tester) async {
    final entry = sampleEntry(
      status: MediaListStatus.completed,
    ).copyWith(completedAt: const FuzzyDate(year: 2024, month: 1, day: 9));
    await tester.pumpWidget(
      wrapCardForTest(
        child: Column(
          children: [
            EntryTrackingCard(
              entry: entry.copyWith(repeat: 2),
              onTap: () {},
              onEdit: () {},
              onQuickPlusOne: () {},
              onStart: () {},
            ),
          ],
        ),
      ),
    );
    expect(find.text('TV • 2023'), findsOneWidget);
    expect(
      find.text('Watched in Jan 2024 • rewatched 2 times'),
      findsOneWidget,
    );
    expect(find.text('2x'), findsNothing);
  });
}
