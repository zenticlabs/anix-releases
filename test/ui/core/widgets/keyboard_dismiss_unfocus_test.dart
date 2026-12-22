import 'package:anix/ui/core/widgets/keyboard_dismiss_unfocus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('closing the keyboard unfocuses the text field', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      MaterialApp(
        home: KeyboardDismissUnfocus(
          child: Scaffold(body: TextField(focusNode: focus)),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 800);
    await tester.pump();
    expect(focus.hasFocus, isTrue);

    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump();
    expect(focus.hasFocus, isFalse);
  });
}
