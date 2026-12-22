import 'package:anix/ui/core/widgets/balanced_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

void main() {
  Future<Size> sizeOf(WidgetTester tester, String text) async {
    await tester.pumpWidget(
      wrapCardForTest(
        child: Align(
          alignment: Alignment.topLeft,
          heightFactor: 1,
          child: SizedBox(
            width: 300,
            child: Align(
              alignment: Alignment.topLeft,
              heightFactor: 1,
              child: BalancedText(
                text,
                style: const TextStyle(fontSize: 20, height: 1),
                maxLines: 3,
              ),
            ),
          ),
        ),
      ),
    );
    return tester.getSize(find.text(text));
  }

  testWidgets('evens out the lines without adding one', (tester) async {
    // 20 px a letter in tests: "aaaa bbbb cccc" fills the first line.
    final size = await sizeOf(tester, 'aaaa bbbb cccc d');
    expect(size.height, 40);
    expect(size.width, lessThan(240));
  });

  testWidgets('leaves a single line alone', (tester) async {
    expect((await sizeOf(tester, 'aaaa bbbb')).height, 20);
  });

  testWidgets('works where the height is measured first', (tester) async {
    await tester.pumpWidget(
      wrapCardForTest(
        child: IntrinsicHeight(
          child: BalancedText(
            'A title long enough to take more than one line here',
            style: const TextStyle(fontSize: 20),
            maxLines: 2,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('never breaks a word to even out the lines', (tester) async {
    const style = TextStyle(fontSize: 20);
    const text = 'Reincarnated as a Sword';
    await tester.pumpWidget(
      wrapCardForTest(
        width: 292,
        child: Align(
          alignment: Alignment.topLeft,
          child: BalancedText(text, style: style, maxLines: 2),
        ),
      ),
    );
    // Test glyphs are as wide as the font size.
    expect(
      tester.getSize(find.text(text)).width,
      greaterThanOrEqualTo('Reincarnated'.length * 20),
    );
  });
}
