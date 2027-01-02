import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/features/legal/views/legal_view.dart';
import 'package:anix/ui/features/legal/views/posting_terms_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget home, {double scale = 1}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(360, 780),
      textScaler: TextScaler.linear(scale),
    ),
    child: home,
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // A text a widget test was still reading never arrives in the next test.
  setUp(rootBundle.clear);

  test('every language has both texts, with the same sections', () async {
    for (final document in LegalDocument.values) {
      final sections = <int>{};
      for (final locale in AppLocalizations.supportedLocales) {
        final text = await rootBundle.loadString(
          'assets/legal/${document.name}_${locale.languageCode}.md',
        );
        sections.add('\n## '.allMatches(text).length);
      }
      expect(sections, hasLength(1), reason: document.name);
    }
  });

  testWidgets('shows the policy in the app language', (tester) async {
    await tester.pumpWidget(
      _app(const LegalView(document: LegalDocument.privacy), scale: 1.6),
    );
    await tester.runAsync(
      () => rootBundle.loadString('assets/legal/privacy_en.md'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your AniList account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the posting rules fit at 1.6x text', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: PostingTermsSheet(onOpenTerms: () {}, onOpenPrivacy: () {}),
        ),
        scale: 1.6,
      ),
    );
    expect(find.text('Accept the terms and continue'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
