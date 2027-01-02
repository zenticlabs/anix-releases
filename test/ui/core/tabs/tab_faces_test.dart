import 'package:anix/ui/core/tabs/tab_faces.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('takes the same place however many people there are', (
    tester,
  ) async {
    Size? size;
    for (var count = 0; count <= 4; count++) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(child: TabFaces(urls: List.filled(count, null))),
        ),
      );
      size ??= tester.getSize(find.byType(TabFaces));
      expect(tester.getSize(find.byType(TabFaces)), size, reason: '$count');
      expect(find.byType(MediaCover), findsNWidgets(count.clamp(0, 3)));
    }
  });
}
