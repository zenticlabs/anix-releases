import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/widgets/media_type_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('MediaTypeSelector switches between anime and manga', (
    WidgetTester tester,
  ) async {
    var selected = MediaType.anime;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Center(
              child: MediaTypeSelector(
                selected: selected,
                onChanged: (next) => setState(() => selected = next),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Anime'), findsOneWidget);
    expect(find.text('Manga'), findsOneWidget);

    await tester.tap(find.text('Manga'));
    await tester.pumpAndSettle();
    expect(selected, MediaType.manga);

    await tester.tap(find.text('Anime'));
    await tester.pumpAndSettle();
    expect(selected, MediaType.anime);
  });

  testWidgets('MediaTypeSelector does not overflow under 1.6x TextScaler', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
          child: Scaffold(
            body: SizedBox(
              width: 240,
              child: MediaTypeSelector(
                selected: MediaType.anime,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('each compact side is at least 44x44 to the touch', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: MediaTypeSelector(
              selected: MediaType.anime,
              onChanged: (_) {},
              compact: true,
            ),
          ),
        ),
      ),
    );
    final sides = find.descendant(
      of: find.byType(MediaTypeSelector),
      matching: find.byType(GestureDetector),
    );
    for (final side in sides.evaluate()) {
      expect(side.size!.width, greaterThanOrEqualTo(44));
      expect(side.size!.height, greaterThanOrEqualTo(44));
    }
  });
}
