import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_progress_count.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_step_button.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_tracking_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../helpers/pump.dart';
import '../../../../../helpers/sample_entries.dart';

/// The progress counts on screen; the number and its total are two texts.
List<String> counts(WidgetTester tester) => [
  for (final count in find.byType(EntryProgressCount).evaluate())
    tester
        .widgetList<Text>(
          find.descendant(
            of: find.byWidget(count.widget),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.data ?? text.textSpan!.toPlainText())
        .join(),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'EntryTrackingCard adapts actions for planning, current, and completed',
    (WidgetTester tester) async {
      const media = Media(
        id: 1,
        type: MediaType.anime,
        status: 'FINISHED',
        averageScore: 90,
        seasonYear: 2023,
        title: MediaTitle(userPreferred: 'Frieren'),
        episodes: 28,
      );

      var starts = 0;
      var plusOnes = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
          home: Scaffold(
            body: Column(
              children: [
                EntryTrackingCard(
                  entry: const MediaListEntry(
                    id: 1,
                    mediaId: 1,
                    status: MediaListStatus.planning,
                    score: 0,
                    progress: 0,
                    media: media,
                  ),
                  onTap: () {},
                  onEdit: () {},
                  onQuickPlusOne: () => plusOnes++,
                  onStart: () => starts++,
                ),
                EntryTrackingCard(
                  entry: const MediaListEntry(
                    id: 2,
                    mediaId: 1,
                    status: MediaListStatus.completed,
                    score: 9.5,
                    progress: 28,
                    repeat: 2,
                    media: media,
                  ),
                  onTap: () {},
                  onEdit: () {},
                  onQuickPlusOne: () => plusOnes++,
                  onStart: () => starts++,
                ),
                EntryTrackingCard(
                  entry: const MediaListEntry(
                    id: 3,
                    mediaId: 1,
                    status: MediaListStatus.current,
                    score: 0,
                    progress: 10,
                    media: media,
                  ),
                  onTap: () {},
                  onEdit: () {},
                  onQuickPlusOne: () => plusOnes++,
                  onStart: () => starts++,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Start'), findsOneWidget);
      expect(find.byType(EntryStepButton), findsOneWidget);
      expect(find.text('2x'), findsOneWidget);
      // A completed title has nothing left to mark: no bar.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.text('Start'));
      await tester.tap(find.byType(EntryStepButton));
      expect(starts, 1);
      expect(plusOnes, 1);
    },
  );

  testWidgets(
    'EntryTrackingCard hides community averageScore for all statuses',
    (tester) async {
      await tester.pumpWidget(
        wrapCardForTest(
          child: Column(
            children: [
              EntryTrackingCard(
                entry: sampleEntry(
                  id: 1,
                  status: MediaListStatus.planning,
                  score: 0,
                  progress: 0,
                ),
                onTap: () {},
                onEdit: () {},
                onQuickPlusOne: () {},
                onStart: () {},
              ),
              EntryTrackingCard(
                entry: sampleEntry(
                  id: 2,
                  status: MediaListStatus.completed,
                  score: 9.0,
                  progress: 13,
                ),
                onTap: () {},
                onEdit: () {},
                onQuickPlusOne: () {},
                onStart: () {},
              ),
              EntryTrackingCard(
                entry: sampleEntry(id: 3, score: 8.0, progress: 5),
                onTap: () {},
                onEdit: () {},
                onQuickPlusOne: () {},
                onStart: () {},
              ),
            ],
          ),
        ),
      );

      expect(find.text('90%'), findsNothing);
    },
  );

  testWidgets(
    'EntryTrackingCard shows cover status icon only when showListStatusBadge is true and renders clean genres & colored airing status',
    (tester) async {
      await tester.pumpWidget(
        wrapCardForTest(
          child: Column(
            children: [
              EntryTrackingCard(
                entry: sampleEntry(id: 21, mediaStatus: 'RELEASING'),
                showListStatusBadge: true,
                onTap: () {},
                onEdit: () {},
                onQuickPlusOne: () {},
                onStart: () {},
              ),
              const SizedBox(height: 8),
              EntryTrackingCard(
                entry: sampleEntry(id: 22, status: MediaListStatus.completed),
                onTap: () {},
                onEdit: () {},
                onQuickPlusOne: () {},
                onStart: () {},
              ),
            ],
          ),
        ),
      );

      expect(find.byIcon(AppIcons.visible), findsOneWidget);
      expect(find.byIcon(AppIcons.check), findsNothing);
      expect(find.textContaining('Watching'), findsNothing);
      expect(find.text('Action  Adventure  Mystery'), findsNWidgets(2));
      expect(find.text('TV • 2023 • Releasing'), findsOneWidget);
      expect(find.text('TV • 2023'), findsOneWidget);

      final releasingText = tester.widget<Text>(
        find.text('TV • 2023 • Releasing'),
      );
      final spans = (releasingText.textSpan! as TextSpan).children!;
      final statusSpan = spans.last as TextSpan;
      expect(statusSpan.text, 'Releasing');
      expect(statusSpan.style?.color, const Color(0xFF4ADE80));
    },
  );

  testWidgets(
    'EntryTrackingCard renders unified X / total and lone progress, and none when completed',
    (tester) async {
      await tester.pumpWidget(
        wrapCardForTest(
          child: Column(
            children: [
              EntryTrackingCard(
                entry: sampleEntry(id: 31),
                onTap: () {},
                onEdit: () {},
                onQuickPlusOne: () {},
                onStart: () {},
              ),
              EntryTrackingCard(
                entry: sampleEntry(
                  id: 32,
                  progress: 9,
                  episodes: null,
                  mediaStatus: 'RELEASING',
                ),
                onTap: () {},
                onEdit: () {},
                onQuickPlusOne: () {},
                onStart: () {},
              ),
              EntryTrackingCard(
                entry: sampleEntry(
                  id: 33,
                  status: MediaListStatus.completed,
                  progress: 13,
                ),
                onTap: () {},
                onEdit: () {},
                onQuickPlusOne: () {},
                onStart: () {},
              ),
            ],
          ),
        ),
      );

      expect(find.byIcon(AppIcons.filters), findsNothing);
      expect(counts(tester), ['4 / 13', '9 / ?']);
      // Empty without a known total: it would have to make one up.
      final rings = tester
          .widgetList<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .map((ring) => ring.value);
      expect(rings, [4 / 13, 0]);
    },
  );

  testWidgets('EntryTrackingCard splits cover tap vs body tap', (tester) async {
    var tap = 0;
    var coverTap = 0;
    await tester.pumpWidget(
      wrapCardForTest(
        child: EntryTrackingCard(
          entry: sampleEntry(id: 41),
          onTap: () => tap++,
          onCoverTap: () => coverTap++,
          onEdit: () {},
          onQuickPlusOne: () {},
          onStart: () {},
        ),
      ),
    );

    await tester.tap(find.byType(MediaCover), warnIfMissed: false);
    await tester.pump();
    expect(coverTap, 1);
    expect(tap, 0);

    await tester.tap(find.text("Frieren: Beyond Journey's End"));
    await tester.pump();
    expect(tap, 1);
    expect(coverTap, 1);
  });

  testWidgets(
    'AppScoreStyle.compact renders top-right beside title like other styles with zero overflow at 1.6x TextScaler',
    (tester) async {
      ScoreStyleController.set(AppScoreStyle.compact);
      addTearDown(() => ScoreStyleController.set(AppScoreStyle.minimal));

      await tester.pumpWidget(
        wrapCardForTest(
          textScale: 1.6,
          child: EntryTrackingCard(
            entry: sampleEntry(id: 50),
            onTap: () {},
            onEdit: () {},
            onQuickPlusOne: () {},
            onStart: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final badgeFinder = find.byType(AppScoreBadge);
      expect(badgeFinder, findsOneWidget);

      final titleTopRow = find.ancestor(
        of: find.text("Frieren: Beyond Journey's End"),
        matching: find.byType(Row),
      );
      final badgeInTitleRow = find.descendant(
        of: titleTopRow.first,
        matching: badgeFinder,
      );
      expect(badgeInTitleRow, findsOneWidget);

      final wrapFinder = find.byType(Wrap);
      final badgeInMetaWrap = find.descendant(
        of: wrapFinder,
        matching: badgeFinder,
      );
      expect(badgeInMetaWrap, findsNothing);
    },
  );

  testWidgets('an airing title shows what is left to watch or the next one', (
    tester,
  ) async {
    MediaListEntry airing(int id, int progress) => MediaListEntry(
      id: id,
      mediaId: id,
      status: MediaListStatus.current,
      score: 0,
      progress: progress,
      media: Media(
        id: id,
        type: MediaType.anime,
        status: 'RELEASING',
        format: 'TV',
        title: MediaTitle(userPreferred: 'Title $id'),
        nextAiringEpisode: AiringEpisode(
          episode: 11,
          airingAt:
              DateTime.now()
                  .add(const Duration(days: 4, hours: 2))
                  .millisecondsSinceEpoch ~/
              1000,
        ),
      ),
    );
    Widget card(MediaListEntry entry) => EntryTrackingCard(
      entry: entry,
      onTap: () {},
      onEdit: () {},
      onQuickPlusOne: () {},
      onStart: () {},
    );
    await tester.pumpWidget(
      wrapCardForTest(
        child: Column(children: [card(airing(1, 10)), card(airing(2, 8))]),
      ),
    );

    expect(find.text('TV • Ep 11 in 4 days'), findsOneWidget);
    expect(find.text('TV • 2 episodes to watch'), findsOneWidget);
    expect(counts(tester), contains('8 / ?'));
    // Caught up: the same card, its plus dimmed until the next one airs.
    final buttons = tester
        .widgetList<EntryStepButton>(find.byType(EntryStepButton))
        .toList();
    expect(buttons.map((b) => b.entry.id), [1, 2]);
    expect(buttons.first.onTap, isNull);
    expect(buttons.last.onTap, isNotNull);
    final bars = tester
        .widgetList<CircularProgressIndicator>(
          find.byType(CircularProgressIndicator),
        )
        .map((bar) => bar.value);
    expect(bars, [1.0, 0.8]);
  });

  testWidgets('a title that has not premiered cannot be started', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapCardForTest(
        child: EntryTrackingCard(
          entry: sampleEntry(
            status: MediaListStatus.planning,
            progress: 0,
            episodes: null,
            mediaStatus: 'NOT_YET_RELEASED',
          ),
          onTap: () {},
          onEdit: () {},
          onQuickPlusOne: () {},
          onStart: () {},
        ),
      ),
    );
    expect(find.text('Start'), findsNothing);
    expect(find.textContaining('Coming soon'), findsOneWidget);
  });
}
