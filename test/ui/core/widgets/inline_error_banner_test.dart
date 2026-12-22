import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

void main() {
  const offline = AniListException(AniListErrorCode.offline);

  testWidgets('shows the error and retries', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      wrapCardForTest(
        child: InlineErrorBanner(error: offline, onRetry: () => retries++),
      ),
    );
    expect(find.textContaining('Check your network'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('offline over saved content says so, at large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: InlineErrorBanner(
          error: offline,
          showsSaved: true,
          onRetry: () {},
        ),
      ),
    );
    expect(find.text('Offline. Showing saved data.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
