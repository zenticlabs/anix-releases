import 'package:anix/ui/features/feed/views/widgets/feed_skeleton.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('shows the real titles and fits large text', (tester) async {
    await tester.pumpWidget(
      wrapCardForTest(textScale: 1.6, child: const FeedSkeleton()),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Watching now'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
