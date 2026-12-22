import 'package:anix/core/config/app_config.dart';
import 'package:anix/ui/features/profile/views/about_settings_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('About shows Suri, the app title and the AniList link', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AboutSettingsView()));

    final suri = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == AboutSettingsView.suriAsset,
    );
    expect(suri, findsOneWidget);
    expect(find.text(AppConfig.appFullTitle), findsOneWidget);
    expect(find.text('anilist.co'), findsOneWidget);
  });
}
