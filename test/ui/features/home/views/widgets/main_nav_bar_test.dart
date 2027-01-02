import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/home/views/widgets/main_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/nav_bar.dart';

void main() {
  for (final style in AppNavStyle.values) {
    Future<int Function()> pump(
      WidgetTester tester, {
      bool still = false,
    }) async {
      // The font of the tests is much wider than the one of the app.
      tester.view
        ..physicalSize = const Size(440, 700)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var index = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(440, 700),
              textScaler: const TextScaler.linear(1.6),
              disableAnimations: still,
            ),
            child: StatefulBuilder(
              builder: (context, setState) => Scaffold(
                bottomNavigationBar: MainNavBar(
                  style: style,
                  index: index,
                  onSelected: (value) => setState(() => index = value),
                  names: const ['Lista', 'Explorar', 'Feed', 'Perfil'],
                  unread: '12',
                ),
              ),
            ),
          ),
        ),
      );
      return () => index;
    }

    Rect around(WidgetTester tester) =>
        tester.getRect(navTab(0)).expandToInclude(tester.getRect(navTab(3)));

    testWidgets('$style opens tabs without ever changing size', (tester) async {
      final index = await pump(tester);
      final before = around(tester);
      for (final i in [1, 2, 3, 0]) {
        await tester.tap(navTab(i));
        for (var frame = 0; frame < 20; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(around(tester).left, closeTo(before.left, 0.01));
          expect(around(tester).right, closeTo(before.right, 0.01));
        }
        expect(index(), i);
        await tester.pumpAndSettle();
        for (var k = 0; k < 4; k++) {
          final size = tester.getSize(navTab(k));
          expect(size.shortestSide, greaterThanOrEqualTo(44));
        }
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '$style: a tap before the last one settled goes on from there',
      (tester) async {
        await pump(tester);
        final before = around(tester);
        await tester.tap(navTab(3));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        final halfway = tester.getSize(navTab(3)).width;
        await tester.tap(navTab(1));
        await tester.pump();
        expect(tester.getSize(navTab(3)).width, closeTo(halfway, 0.01));
        expect(around(tester).width, closeTo(before.width, 0.01));
        await tester.pumpAndSettle();
        expect(find.text('Explorar'), findsOneWidget);
        expect(find.text('Perfil'), findsNothing);
      },
    );

    if (style == AppNavStyle.floating) {
      testWidgets('one pill runs to the tab that opens, and no icon hops', (
        tester,
      ) async {
        await pump(tester);
        final pill = find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is ShapeDecoration &&
              (widget.decoration as ShapeDecoration).color ==
                  HorizonColors.controlSelected,
        );
        final height = tester.getCenter(find.byIcon(AppIcons.person)).dy;
        final width = tester.getSize(pill).width;
        expect(
          tester.getRect(pill),
          rectMoreOrLessEquals(tester.getRect(navTab(0))),
        );
        await tester.tap(navTab(3));
        await tester.pump();
        var last = tester.getRect(pill).left;
        for (var ms = 0; ms < AppMotion.navBar.inMilliseconds; ms += 10) {
          await tester.pump(const Duration(milliseconds: 10));
          final now = tester.getRect(pill);
          expect(now.left, greaterThanOrEqualTo(last));
          expect(now.width, closeTo(width, 0.01));
          expect(
            tester.getCenter(find.byIcon(AppIcons.personFilled)).dy,
            height,
          );
          last = now.left;
        }
        await tester.pumpAndSettle();
        expect(
          tester.getRect(pill),
          rectMoreOrLessEquals(tester.getRect(navTab(3))),
        );
        // A tap halfway: it turns back from where it is.
        await tester.tap(navTab(0));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));
        final halfway = tester.getRect(pill).left;
        await tester.tap(navTab(2));
        await tester.pump();
        expect(tester.getRect(pill).left, closeTo(halfway, 0.01));
        await tester.pumpAndSettle();
        expect(
          tester.getRect(pill),
          rectMoreOrLessEquals(tester.getRect(navTab(2))),
        );
      });
    }

    testWidgets('$style: reduced motion opens it at once', (tester) async {
      await pump(tester, still: true);
      await tester.tap(navTab(1));
      await tester.pump();
      await tester.pump();
      expect(find.text('Explorar'), findsOneWidget);
      expect(find.text('Lista'), findsNothing);
    });
  }
}
