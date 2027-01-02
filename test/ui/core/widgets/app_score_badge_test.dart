import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/filled_star.dart';
import 'package:anix/ui/core/widgets/star_score.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    ScoreStyleController.set(AppScoreStyle.minimal);
  });

  testWidgets(
    'every AppScoreStyle variants render cleanly at 1.6x TextScaler',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      expect(AppScoreStyle.values, [
        AppScoreStyle.minimal,
        AppScoreStyle.compact,
        AppScoreStyle.rank,
      ]);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
          child: MaterialApp(
            theme: AppTheme.dark,
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final style in AppScoreStyle.values) ...[
                      Text(style.label(ptL10n)),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        children: [
                          AppScoreBadge(
                            score100: 92,
                            displayText: '9.2',
                            styleOverride: style,
                          ),
                          AppScoreBadge(
                            score100: 74,
                            displayText: '7.4',
                            styleOverride: style,
                          ),
                          AppScoreBadge(
                            score100: 45,
                            displayText: '4.5',
                            styleOverride: style,
                          ),
                          AppScoreBadge(
                            score100: 88,
                            displayText: '8.8',
                            styleOverride: style,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.byType(AppScoreBadge),
        findsNWidgets(AppScoreStyle.values.length * 4),
      );
    },
  );

  testWidgets('a cover\'s score follows the picked style and system', (
    tester,
  ) async {
    addTearDown(() => ScoreScale.set('POINT_10_DECIMAL'));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: StarScore(84))),
      ),
    );
    // Minimal: a star filled up to the score, and the number.
    expect(find.text('8.4'), findsOneWidget);
    expect(tester.widget<FilledStar>(find.byType(FilledStar)).share, 0.84);

    ScoreStyleController.set(AppScoreStyle.compact);
    await tester.pump();
    expect(find.text('8.4'), findsOneWidget);
    expect(find.byType(Icon), findsNothing);

    ScoreStyleController.set(AppScoreStyle.rank);
    await tester.pump();
    expect(find.text('A'), findsOneWidget);
    expect(find.text('8.4'), findsOneWidget);

    ScoreScale.set('POINT_100');
    await tester.pump();
    expect(find.text('84'), findsOneWidget);
  });

  test('someone else\'s score is written in the viewer\'s system', () {
    addTearDown(() => ScoreScale.set('POINT_10_DECIMAL'));
    expect(ScoreScale.convert(8, 'POINT_10_DECIMAL'), '8');
    expect(ScoreScale.convert(4, 'POINT_5'), '8.0');
    expect(ScoreScale.convert(85, 'POINT_100'), '8.5');
    ScoreScale.set('POINT_100');
    expect(ScoreScale.convert(85, 'POINT_100'), '85');
  });

  test('scores fall in four colour tiers, 5 not yet poor', () {
    Color c(double s) => AppScoreBadge.semanticColor(s);
    expect(c(80), AppTheme.scoreGreat);
    expect(c(79), AppTheme.scoreGood);
    expect(c(65), AppTheme.scoreGood);
    expect(c(64), AppTheme.scoreFair);
    expect(c(50), AppTheme.scoreFair);
    expect(c(49), AppTheme.scorePoor);
    expect(c(0), AppTheme.textMuted);
  });
}

final AppLocalizations ptL10n = lookupAppLocalizations(const Locale('pt'));
