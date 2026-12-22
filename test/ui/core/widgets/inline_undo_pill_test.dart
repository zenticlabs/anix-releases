import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_tracking_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

MediaListEntry _sampleEntry({
  String title = "Hell's Paradise: Jigokuraku Extended Edition",
  int progress = 4,
  int episodes = 13,
}) {
  return MediaListEntry(
    id: 101,
    mediaId: 501,
    status: MediaListStatus.current,
    score: 8.5,
    progress: progress,
    media: Media(
      id: 501,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: title),
      format: 'TV',
      status: 'FINISHED',
      episodes: episodes,
      seasonYear: 2023,
      genres: const ['Action', 'Adventure', 'Mystery'],
    ),
  );
}

void main() {
  group('InlineUndoPill', () {
    testWidgets(
      'EntryTrackingCard shows Desfazer pill without inline edit icon and triggers callback',
      (tester) async {
        final entry = _sampleEntry();
        var undoCalls = 0;

        await tester.pumpWidget(
          wrapCardForTest(
            child: EntryTrackingCard(
              entry: entry,
              onTap: () {},
              onEdit: () {},
              onQuickPlusOne: () {},
              onStart: () {},
            ),
          ),
        );

        expect(find.byIcon(AppIcons.filters), findsNothing);
        expect(find.text('Undo'), findsNothing);

        await tester.pumpWidget(
          wrapCardForTest(
            child: EntryTrackingCard(
              entry: entry.copyWith(progress: 5),
              onTap: () {},
              onEdit: () {},
              onQuickPlusOne: () {},
              onStart: () {},
              onUndoPlusOne: () => undoCalls++,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(AppIcons.filters), findsNothing);
        expect(find.byType(InlineUndoPill), findsOneWidget);
        expect(find.text('Undo'), findsOneWidget);

        await tester.tap(find.byType(InlineUndoPill));
        await tester.pump();
        expect(undoCalls, 1);
      },
    );

    testWidgets(
      'EntryTrackingCard has zero overflow at 1.6x TextScaler on 360px screen',
      (tester) async {
        final entry = _sampleEntry(
          title: 'A Very Long Anime Title That Wraps Across Two Lines Easily',
          progress: 120,
          episodes: 1000,
        );

        await tester.pumpWidget(
          wrapCardForTest(
            textScale: 1.6,
            child: EntryTrackingCard(
              entry: entry,
              onTap: () {},
              onEdit: () {},
              onQuickPlusOne: () {},
              onStart: () {},
              onUndoPlusOne: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Undo'), findsOneWidget);
      },
    );
  });
}
