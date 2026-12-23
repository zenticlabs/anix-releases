import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a tapped item is not still lit when its page comes back', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        home: Scaffold(
          body: Builder(
            builder: (context) => InkWell(
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => const Scaffold())),
              child: const SizedBox(
                height: 80,
                width: double.infinity,
                child: Text('item'),
              ),
            ),
          ),
        ),
      ),
    );
    final item = find.text('item', skipOffstage: false);
    List<InkFeature>? lit() =>
        // ignore: avoid_dynamic_calls
        (Material.of(tester.element(item)) as dynamic).debugInkFeatures
            as List<InkFeature>?;

    await tester.tap(item);
    await tester.pump();
    expect(lit(), isNotEmpty);
    // Frame by frame, as on the phone, until the new page covers this one.
    for (var i = 0; i < 90; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(lit() ?? const <InkFeature>[], isEmpty);
  });
}
