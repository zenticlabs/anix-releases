import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_switch.dart';
import 'package:anix/ui/features/welcome/views/welcome_layer.dart';
import 'package:anix/ui/features/welcome/views/widgets/welcome_alert_example.dart';
import 'package:anix/ui/features/welcome/views/widgets/welcome_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/sample_entries.dart';
import '../../../../helpers/welcome.dart';

void main() {
  var taps = 0;
  var imports = 0;

  setUp(() => taps = imports = 0);

  Future<void> pumpLayer(
    WidgetTester tester,
    WelcomeParts parts, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Stack(
            children: [
              ListView(
                children: [
                  for (var i = 0; i < 30; i++)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => taps++,
                      child: SizedBox(height: 80, child: Text('row $i')),
                    ),
                ],
              ),
              WelcomeLayer(
                viewModel: parts.welcome,
                navStyle: AppNavStyle.floating,
                onImport: () => imports++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  }

  Future<WelcomeParts> signedIn(
    WidgetTester tester, {
    bool isNew = false,
  }) async => (await tester.runAsync(() async {
    final parts = await welcomeParts([if (!isNew) sampleEntry(id: 1)]);
    await parts.list.loadLists(both: true);
    return parts;
  }))!;

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('a list goes through its three questions', (tester) async {
    final parts = await signedIn(tester);
    await pumpLayer(tester, parts);
    expect(find.text('Hi, leo!'), findsOneWidget);
    await tap(tester, 'Grid');
    expect(parts.list.viewMode, ListViewMode.grid);
    await tap(tester, 'Looks good');

    await tap(tester, 'Fixed');
    expect(parts.auth.session.navStyle, AppNavStyle.fixed);
    await tap(tester, 'Looks good');

    expect(find.byType(WelcomeAlertExample), findsOneWidget);
    expect(find.text('Skip'), findsNothing, reason: '"Not now" is the same');
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(AppSwitch).at(i));
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Not now'), findsNothing);
    expect(find.byType(WelcomeAlertExample), findsNothing);
    await tap(tester, 'Continue without them');
    expect(find.byType(WelcomeCard), findsNothing);
    expect(parts.phone.permissionRequests, 0);
  });

  testWidgets('a new account has two, and may bring its list', (tester) async {
    final parts = await signedIn(tester, isNew: true);
    await pumpLayer(tester, parts);
    expect(find.text('Welcome, leo!'), findsOneWidget);
    await tap(tester, 'I use MyAnimeList');
    expect(imports, 1);
    await tap(tester, 'Got it');
    await tap(tester, 'Looks good');
    expect(find.byType(WelcomeCard), findsNothing);
  });

  testWidgets('the page behind scrolls, and a tap on it waits', (tester) async {
    final parts = await signedIn(tester);
    await pumpLayer(tester, parts);
    await tester.tapAt(const Offset(100, 120));
    await tester.pump(const Duration(milliseconds: 400));
    expect(taps, 0);
    await tester.dragFrom(const Offset(100, 250), const Offset(0, -200));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('row 0'), findsNothing);

    await tap(tester, 'Skip');
    await tester.tapAt(const Offset(100, 120));
    await tester.pump(const Duration(milliseconds: 400));
    expect(taps, 1);
  });

  for (final isNew in [false, true]) {
    testWidgets(
      'large text on a small screen, ${isNew ? 'new' : 'with a '
                'list'}',
      (tester) async {
        final parts = await signedIn(tester, isNew: isNew);
        await pumpLayer(
          tester,
          parts,
          size: const Size(320, 600),
          textScale: 1.6,
        );
        while (parts.welcome.step != null) {
          expect(tester.takeException(), isNull);
          for (final button in find.byType(FilledButton).evaluate()) {
            expect(button.size!.height, greaterThanOrEqualTo(44));
          }
          parts.welcome.next();
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
        }
        expect(tester.takeException(), isNull);
        expect(find.byType(WelcomeCard), findsNothing);
      },
    );
  }
}
