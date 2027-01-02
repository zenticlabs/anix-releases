import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/news/views/news_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const titles = [
    'A new AniX',
    'Your List, all new',
    'Not sure of the score?',
    'Talk to AniX',
  ];

  Future<void> pumpNews(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    bool isStill = false,
    Locale locale = const Locale('en'),
    bool hasAniXForum = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: isStill,
          ),
          child: child!,
        ),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => NewsView(hasAniXForum: hasAniXForum),
              ),
            ),
            child: const Text('app'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('app'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('each one passes by itself and the last one stays', (
    tester,
  ) async {
    await pumpNews(tester);
    expect(find.text(titles[0]), findsOneWidget);
    for (final title in titles.skip(1)) {
      await tester.pump(const Duration(milliseconds: 4600));
      await tester.pump(const Duration(milliseconds: 10));
      expect(find.text(title), findsOneWidget);
    }
    await tester.pump(const Duration(seconds: 6));
    await tester.pump();
    expect(find.text(titles.last), findsOneWidget);
  });

  testWidgets('a build without the forum has no page about it', (tester) async {
    await pumpNews(tester, hasAniXForum: false);
    for (var i = 0; i < titles.length; i++) {
      await tester.tapAt(const Offset(300, 400));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text(titles.last), findsNothing);
    expect(find.text(titles[2]), findsOneWidget);
  });

  testWidgets('a tap or a swipe goes to the next or back', (tester) async {
    await pumpNews(tester);
    Future<void> see(int i) async {
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text(titles[i]), findsOneWidget);
    }

    await tester.tapAt(const Offset(300, 400));
    await see(1);
    await tester.flingFrom(const Offset(300, 400), const Offset(-150, 0), 900);
    await see(2);
    await tester.tapAt(const Offset(40, 400));
    await see(1);
    await tester.flingFrom(const Offset(100, 400), const Offset(150, 0), 900);
    await see(0);
  });

  testWidgets('it waits while it is held', (tester) async {
    await pumpNews(tester);
    final finger = await tester.startGesture(const Offset(300, 400));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 9));
    expect(find.text(titles[0]), findsOneWidget);
    await finger.up();
    await tester.pump();
    expect(find.text(titles[0]), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.text(titles[1]), findsOneWidget);
  });

  testWidgets('the button leaves at any moment', (tester) async {
    await pumpNews(tester);
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(NewsView), findsNothing);
  });

  testWidgets('with reduced motion nothing passes by itself', (tester) async {
    await pumpNews(tester, isStill: true);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    expect(find.text(titles[0]), findsOneWidget);
    await tester.tapAt(const Offset(300, 400));
    await tester.pumpAndSettle();
    expect(find.text(titles[1]), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('large text on a small screen, $locale', (tester) async {
      await pumpNews(
        tester,
        size: const Size(320, 568),
        textScale: 1.6,
        locale: locale,
      );
      for (var i = 0; i < titles.length; i++) {
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(300, 300));
        await tester.pump(const Duration(seconds: 2));
      }
      expect(tester.takeException(), isNull);
    });
  }
}
