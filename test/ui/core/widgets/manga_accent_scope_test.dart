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
          inputDecorationTheme: const InputDecorationTheme(
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.blue),
            ),
          ),
        ),
        home: MangaAccentScope(
          isManga: isManga,
          child: Builder(
            builder: (context) {
              scheme = Theme.of(context).colorScheme;
              final field = Theme.of(context).inputDecorationTheme;
              expect(field.focusedBorder?.borderSide.color, scheme.primary);
              expect(
                Theme.of(context).textSelectionTheme.cursorColor,
                isManga ? scheme.primary : isNull,
              );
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

  testWidgets('what is inside stays as the type changes', (tester) async {
    Future<void> show({required bool isManga}) => tester.pumpWidget(
      MaterialApp(
        home: MangaAccentScope(
          isManga: isManga,
          child: const Material(child: TextField()),
        ),
      ),
    );
    await show(isManga: false);
    await tester.enterText(find.byType(TextField), 'berserk');
    for (final isManga in [true, false]) {
      await show(isManga: isManga);
      expect(find.text('berserk'), findsOneWidget);
    }
  });

  testWidgets('anime mode keeps the theme', (tester) async {
    final scheme = await schemeUnder(tester, false);
    expect(scheme.primary, Colors.blue);
  });
}
