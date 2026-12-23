import 'package:anix/ui/core/widgets/collapsible_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, double height) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              CollapsibleBox(
                maxHeight: 200,
                child: SizedBox(key: const ValueKey('c'), height: height),
              ),
              const Text('below'),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('cuts what is too tall until asked for the rest', (tester) async {
    await pump(tester, 500);
    expect(tester.getTopLeft(find.text('below')).dy, lessThan(260));
    await tester.tap(find.text('Read more'));
    await tester.pump();
    expect(tester.getTopLeft(find.text('below')).dy, 500);
    expect(find.text('Read more'), findsNothing);
  });

  testWidgets('leaves alone what fits', (tester) async {
    await pump(tester, 150);
    expect(find.text('Read more'), findsNothing);
    expect(tester.getTopLeft(find.text('below')).dy, 150);
  });

  testWidgets('cuts text between two lines', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ListView(
          children: [
            CollapsibleBox(
              maxHeight: 90,
              child: Text(
                List.filled(12, 'line').join('\n'),
                style: const TextStyle(fontSize: 20, height: 1),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(SingleChildScrollView)).height, 80);
  });
}
