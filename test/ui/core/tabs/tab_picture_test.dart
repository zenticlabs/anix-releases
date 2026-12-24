import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/tabs/tab_picture.dart';
import 'package:anix/ui/core/widgets/blurred_cover.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

void main() {
  const cover = 'https://example.com/cover.jpg';
  const banner = 'https://example.com/banner.jpg';

  Future<void> pump(
    WidgetTester tester, {
    String? bannerImage,
    bool sharpCover = false,
  }) => tester.pumpWidget(
    wrapCardForTest(
      child: SizedBox(
        height: 200,
        child: TabPicture(
          sharpCover: sharpCover,
          media: Media(
            id: 1,
            type: MediaType.anime,
            title: const MediaTitle(userPreferred: 'Title'),
            coverLarge: cover,
            bannerImage: bannerImage,
          ),
        ),
      ),
    ),
  );

  testWidgets('a title without a banner shows its cover, blurred or sharp', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byType(BlurredCover), findsOneWidget);

    await pump(tester, sharpCover: true);
    expect(find.byType(BlurredCover), findsNothing);
    final picture = tester.widget<MediaCover>(find.byType(MediaCover));
    expect(picture.imageUrl, cover);
    expect(picture.alignment, isNot(Alignment.center));
  });

  testWidgets('the banner comes first', (tester) async {
    await pump(tester, bannerImage: banner, sharpCover: true);
    final picture = tester.widget<MediaCover>(find.byType(MediaCover));
    expect(picture.imageUrl, banner);
    expect(picture.alignment, Alignment.center);
  });
}
