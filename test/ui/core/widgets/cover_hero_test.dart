import 'dart:async';

import 'package:anix/ui/core/widgets/cover_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget page(List<Widget> children) => MaterialApp(
    home: Scaffold(body: Column(children: children)),
  );

  Widget cover(String url, Key key) => CoverHero(
    key: key,
    url: url,
    child: const SizedBox(width: 40, height: 60),
  );

  testWidgets('the only cover of a URL on screen is the source', (
    tester,
  ) async {
    await tester.pumpWidget(page([cover('a', const Key('a'))]));
    expect(CoverHero.tagFor('a'), isNotNull);
    expect(CoverHero.tagFor('b'), isNull);
  });

  testWidgets('with duplicates, the touched cover is the source', (
    tester,
  ) async {
    await tester.pumpWidget(
      page([cover('a', const Key('first')), cover('a', const Key('second'))]),
    );
    expect(CoverHero.tagFor('a'), isNull);

    await tester.tap(find.byKey(const Key('second')));
    final second = tester.state(find.byKey(const Key('second')));
    expect(CoverHero.tagFor('a'), same(second));
  });

  testWidgets('a touch beside a cover picks the one of that card', (
    tester,
  ) async {
    Widget card(String name) => Row(
      children: [
        cover('a', Key(name)),
        Expanded(child: Text(name, textAlign: TextAlign.end)),
      ],
    );
    await tester.pumpWidget(page([card('first'), card('second')]));
    await tester.tap(find.text('second'), warnIfMissed: false);
    expect(
      CoverHero.tagFor('a'),
      same(tester.state(find.byKey(const Key('second')))),
    );
  });

  testWidgets('covers in a tab not shown or scrolled away do not count', (
    tester,
  ) async {
    Widget tabs(int index) => MaterialApp(
      home: IndexedStack(
        index: index,
        children: [
          cover('a', const Key('hidden')),
          ListView(
            children: [
              cover('a', const Key('shown')),
              const SizedBox(height: 560),
              cover('b', const Key('below')),
            ],
          ),
        ],
      ),
    );
    await tester.pumpWidget(tabs(1));
    expect(
      CoverHero.tagFor('a'),
      same(tester.state(find.byKey(const Key('shown')))),
    );
    expect(CoverHero.tagFor('b'), isNull);
  });

  testWidgets('another picture fades into the cover, and back', (tester) async {
    const banner = ColoredBox(color: Colors.red, child: SizedBox.expand());
    const art = ColoredBox(color: Colors.blue, child: SizedBox.expand());
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const Center(
              child: SizedBox(
                width: 200,
                height: 90,
                child: CoverHero(url: 'a', morphs: true, child: banner),
              ),
            );
          },
        ),
      ),
    );
    final tag = CoverHero.tagFor('a');
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 80,
              height: 120,
              child: CoverHero.destination(tag: tag, child: art),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byWidget(banner), findsOneWidget);
    expect(find.byWidget(art), findsOneWidget);
    await tester.pumpAndSettle();
    Navigator.of(context).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byWidget(banner), findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('every cover has its own hero tag', (tester) async {
    await tester.pumpWidget(
      page([cover('a', const Key('first')), cover('a', const Key('second'))]),
    );
    final tags = tester.widgetList<Hero>(find.byType(Hero)).map((h) => h.tag);
    expect(tags.toSet(), hasLength(2));
  });
}
