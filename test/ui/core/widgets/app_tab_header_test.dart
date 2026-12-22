import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/widgets/app_tab_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'AppTabHeader maintains consistent 48px row height with small trailing',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
          home: Scaffold(
            body: AppTabHeader(
              title: 'My List',
              trailing: const SizedBox(height: 34, width: 80),
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(AppTabHeader));
      // 12 (top) + 48 (minHeight) + 10 (bottom) = 70
      expect(size.height, 70);
    },
  );
}
