import 'dart:io';

import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every SuriPose has its asset file', () {
    for (final pose in SuriPose.values) {
      expect(File(pose.assetPath).existsSync(), isTrue, reason: pose.name);
    }
  });

  test('SuriPose.forError picks offline for network failures', () {
    for (final code in [
      AniListErrorCode.offline,
      AniListErrorCode.timeout,
      AniListErrorCode.unreachable,
    ]) {
      expect(SuriPose.forError(AniListException(code)), SuriPose.offline);
    }
    expect(
      SuriPose.forError(const AniListException(AniListErrorCode.http)),
      SuriPose.tryAgain,
    );
    expect(
      SuriPose.forError(const AniListException(AniListErrorCode.userNotFound)),
      SuriPose.searchNoResults,
    );
    expect(SuriPose.forError(StateError('boom')), SuriPose.tryAgain);
  });

  Widget wrap(Widget child) => MaterialApp(
    theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
    home: Scaffold(body: child),
  );

  testWidgets('ErrorEmptyState shows Suri instead of the icon', (tester) async {
    await tester.pumpWidget(
      wrap(
        const ErrorEmptyState(
          pose: SuriPose.emptyList,
          title: 'Nothing here',
          message: 'Add your first title',
        ),
      ),
    );

    expect(find.byType(SuriIllustration), findsOneWidget);
    expect(find.text('Nothing here'), findsOneWidget);
  });
}
