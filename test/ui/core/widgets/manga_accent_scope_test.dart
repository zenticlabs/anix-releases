import 'package:anix/ui/core/widgets/manga_accent_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<ColorScheme> schemeUnder(WidgetTester tester, bool isManga) async {
    late ColorScheme scheme;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: const ColorScheme.dark(
            primary: Colors.blue,
            secondary: Colors.orange,
          ),
        ),
        home: MangaAccentScope(
          isManga: isManga,
          child: Builder(
            builder: (context) {
              scheme = Theme.of(context).colorScheme;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return scheme;
  }

  testWidgets('manga mode makes the secondary color primary', (tester) async {
    final scheme = await schemeUnder(tester, true);
    expect(scheme.primary, Colors.orange);
  });

  testWidgets('anime mode keeps the theme', (tester) async {
    final scheme = await schemeUnder(tester, false);
    expect(scheme.primary, Colors.blue);
  });
}
