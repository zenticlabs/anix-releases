import 'package:anix/ui/core/widgets/app_switch.dart';
import 'package:anix/ui/core/widgets/app_switch_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('a tap anywhere on the row flips the switch', (tester) async {
    var value = false;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => AppSwitchTile(
            title: 'Replies',
            subtitle: 'On your activities',
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Replies'));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    await tester.tap(find.byType(AppSwitch));
    await tester.pumpAndSettle();
    expect(value, isFalse);
  });

  testWidgets('disabled does nothing and keeps a 44 px target', (tester) async {
    await tester.pumpWidget(
      host(const AppSwitchTile(title: 'Likes', value: true, onChanged: null)),
    );
    await tester.tap(find.text('Likes'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    final size = tester.getSize(find.byType(AppSwitch));
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
  });
}
