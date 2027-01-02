import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/ui/core/widgets/nav_style_selector.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

void main() {
  testWidgets('picks a bar, at a large text too', (tester) async {
    AppNavStyle? picked;
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: NavStyleSelector(
          selected: AppNavStyle.floating,
          onSelect: (style) => picked = style,
        ),
      ),
    );
    await tester.tap(find.text('Fixed'));
    expect(picked, AppNavStyle.fixed);
    expect(tester.takeException(), isNull);
  });
}
