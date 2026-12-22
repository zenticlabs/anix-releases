import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_highlight.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';
import '../../../../../helpers/sample_entries.dart';

void main() {
  final tapped = <String>[];

  Widget highlight(MediaListEntry entry, {bool undo = false}) =>
      wrapCardForTest(
        textScale: 1.6,
        child: MyListHighlight(
          entry: entry,
          onTap: () => tapped.add('edit'),
          onCoverTap: () => tapped.add('details'),
          onQuickPlusOne: () => tapped.add('plus'),
          onStart: () => tapped.add('start'),
          onUndoPlusOne: undo ? () => tapped.add('undo') : null,
        ),
      );

  Iterable<SuriPose> poses(WidgetTester tester) => tester
      .widgetList<SuriIllustration>(find.byType(SuriIllustration))
      .map((suri) => suri.pose);

  setUp(tapped.clear);

  testWidgets('continues with +1 and can undo it, quietly', (tester) async {
    await tester.pumpWidget(highlight(sampleEntry()));
    expect(tester.takeException(), isNull);
    expect(find.text('CONTINUE'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text(' / 13'), findsOneWidget);
    expect(find.textContaining('TV', findRichText: true), findsOneWidget);
    expect(poses(tester), isEmpty);
    await tester.tap(find.byIcon(AppIcons.add));

    await tester.pumpWidget(highlight(sampleEntry(progress: 5), undo: true));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('4'), findsNothing);
    expect(poses(tester), isEmpty);
    expect(find.byType(MediaCover), findsOneWidget);
    await tester.tap(find.byType(InlineUndoPill));
    expect(tapped, ['plus', 'undo']);
  });

  testWidgets('a finished title can be scored, without Suri', (tester) async {
    await tester.pumpWidget(
      highlight(
        sampleEntry(status: MediaListStatus.completed, progress: 13, score: 0),
        undo: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('COMPLETED'), findsOneWidget);
    expect(find.byType(MediaCover), findsOneWidget);
    expect(poses(tester), isEmpty);
    await tester.tap(find.text('Rate'));
    await tester.tap(find.byType(InlineUndoPill));
    expect(tapped, ['edit', 'undo']);

    // Nothing to ask when it already has a score.
    await tester.pumpWidget(
      highlight(
        sampleEntry(status: MediaListStatus.completed, progress: 13),
        undo: true,
      ),
    );
    expect(find.text('Rate'), findsNothing);
  });

  testWidgets('a planned title keeps the same layout and can be started', (
    tester,
  ) async {
    await tester.pumpWidget(
      highlight(sampleEntry(status: MediaListStatus.planning, progress: 0)),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(MediaCover), findsOneWidget);
    expect(poses(tester), isEmpty);
    await tester.tap(find.text('Start'));
    expect(tapped, ['start']);
  });
}
