import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/app_update/views/widgets/update_notes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('only the line above a list is a heading', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: UpdateNotes(notes: 'Hello\n\nFixed\n\n• One\n• Two\n\nBye'),
        ),
      ),
    );
    TextStyle? style(String text) => tester.widget<Text>(find.text(text)).style;
    expect(style('Fixed'), AppTheme.subSectionTitleStyle);
    for (final plain in ['Hello', 'One', 'Two', 'Bye']) {
      expect(style(plain), isNot(AppTheme.subSectionTitleStyle));
    }
  });
}
