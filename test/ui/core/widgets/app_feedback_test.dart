import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'showAppSnackBar auto-dismisses even when an action button is shown',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showAppSnackBar(
                    context,
                    'Progresso atualizado',
                    type: AppSnackBarType.success,
                    actionLabel: 'Undo',
                    onAction: () {},
                  );
                },
                child: const Text('Mostrar'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mostrar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Progresso atualizado'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);

      // Past default action duration (3200ms) + exit animation (190ms), it must disappear.
      await tester.pump(const Duration(milliseconds: 3500));
      await tester.pumpAndSettle();
      expect(find.text('Progresso atualizado'), findsNothing);
    },
  );

  testWidgets('a milestone toast shows Suri in place of the type icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showAppSnackBar(
                context,
                'Posted',
                type: AppSnackBarType.success,
                pose: SuriPose.postSent,
              ),
              child: const Text('Show'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show'));
    await tester.pump(const Duration(milliseconds: 300));
    final suri = tester.widget<SuriIllustration>(find.byType(SuriIllustration));
    expect(suri.pose, SuriPose.postSent);
    expect(find.byIcon(AppIcons.check), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
