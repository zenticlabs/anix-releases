import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    ScoreStyleController.set(AppScoreStyle.minimal);
  });

  testWidgets(
    'all 4 AppScoreStyle variants render cleanly across card, cover, and table contexts at 1.6x TextScaler',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      expect(AppScoreStyle.values, [
        AppScoreStyle.minimal,
        AppScoreStyle.compact,
        AppScoreStyle.fraction,
        AppScoreStyle.rank,
      ]);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
          child: MaterialApp(
            theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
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
                            slashDenominator: '/10',
                            styleOverride: style,
                          ),
                          AppScoreBadge(
                            score100: 74,
                            displayText: '7.4',
                            slashDenominator: '/10',
                            contextType: AppScoreContext.table,
                            styleOverride: style,
                          ),
                          AppScoreBadge(
                            score100: 45,
                            displayText: '4.5',
                            slashDenominator: '/10',
                            styleOverride: style,
                          ),
                          AppScoreBadge(
                            score100: 88,
                            displayText: '88%',
                            contextType: AppScoreContext.cover,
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
