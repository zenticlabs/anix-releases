import 'package:anix/ui/core/widgets/switch_fade.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget page(int value, {bool still = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: SwitchFade(
        value: value,
        builder: (_, opacity) => FadeTransition(
          key: const ValueKey('fade'),
          opacity: opacity,
          child: Text('$value'),
        ),
      ),
    ),
  );

  double opacity(WidgetTester tester) => tester
      .widget<FadeTransition>(find.byKey(const ValueKey('fade')))
      .opacity
      .value;

  testWidgets('fades in on a change, not at first', (tester) async {
    await tester.pumpWidget(page(0));
    expect(opacity(tester), 1);

    await tester.pumpWidget(page(1));
    expect(opacity(tester), SwitchFade.startOpacity);
    expect(find.text('1'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(opacity(tester), 1);
  });

  testWidgets('just switches with reduced motion', (tester) async {
    await tester.pumpWidget(page(0, still: true));
    await tester.pumpWidget(page(1, still: true));
    expect(opacity(tester), 1);
  });
}
