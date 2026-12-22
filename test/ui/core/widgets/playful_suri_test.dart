import 'package:anix/ui/core/widgets/playful_suri.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String shownAsset(WidgetTester tester) {
    final image = tester.widgetList<Image>(find.byType(Image)).last;
    return (image.image as AssetImage).assetName;
  }

  testWidgets('each tap swaps Suri to the next pose', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: PlayfulSuri(initialAsset: SuriPose.allCaughtUp.assetPath),
        ),
      ),
    );
    expect(shownAsset(tester), SuriPose.allCaughtUp.assetPath);

    await tester.tap(find.byType(PlayfulSuri));
    await tester.pumpAndSettle();
    expect(shownAsset(tester), PlayfulSuri.cheerfulPoses[0].assetPath);

    await tester.tap(find.byType(PlayfulSuri));
    await tester.pumpAndSettle();
    expect(shownAsset(tester), PlayfulSuri.cheerfulPoses[1].assetPath);
  });
}
