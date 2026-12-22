import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/rate_limit_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ValueNotifier<DateTime?> waitingUntil;
  var taps = 0;

  setUp(() {
    waitingUntil = ValueNotifier(null);
    taps = 0;
  });
  tearDown(() => waitingUntil.dispose());

  Future<void> pump(WidgetTester tester, {double textScale = 1}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: RateLimitNotice(
              waitingUntil: waitingUntil,
              isOverNavigationBar: () => false,
              now: tester.binding.clock.now,
              child: child!,
            ),
          ),
          home: Scaffold(
            body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );

  void waitFor(WidgetTester tester, int seconds) => waitingUntil.value = tester
      .binding
      .clock
      .now()
      .add(Duration(seconds: seconds));

  testWidgets('counts down, lets touches through and leaves by itself', (
    tester,
  ) async {
    await pump(tester);
    expect(find.textContaining('AniList'), findsNothing);

    waitFor(tester, 24);
    await tester.pump();
    expect(find.textContaining('24s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('23s'), findsOneWidget);

    await tester.tapAt(tester.getCenter(find.textContaining('23s')));
    expect(taps, 1);

    waitingUntil.value = null;
    await tester.pump();
    expect(find.textContaining('AniList'), findsNothing);
  });

  testWidgets('short waits show nothing', (tester) async {
    await pump(tester);
    waitFor(tester, 2);
    await tester.pump();
    expect(find.textContaining('AniList'), findsNothing);
  });

  testWidgets('fits a narrow screen at 1.6x text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, textScale: 1.6);
    waitFor(tester, 60);
    await tester.pump();
    expect(find.textContaining('60s'), findsOneWidget);
    expect(tester.takeException(), isNull);
    waitingUntil.value = null;
    await tester.pump();
  });
}
