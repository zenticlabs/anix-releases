import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/profile/views/widgets/edit_profile_images_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('returns true when the user opens AniList settings', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  result = await showEditProfileImagesSheet(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Avatar and banner'), findsOneWidget);
    await tester.tap(find.text('Open AniList settings'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
  });
}
