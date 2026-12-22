import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/widgets/top_picture.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Media _media({String? banner}) => Media(
  id: 1,
  type: MediaType.anime,
  title: const MediaTitle(userPreferred: 'Title'),
  coverLarge: 'https://x/cover.jpg',
  bannerImage: banner,
);

void main() {
  Future<void> pump(WidgetTester tester, Media? media) => tester.pumpWidget(
    MaterialApp(
      home: FeedBackdrop(key: UniqueKey(), media: media),
    ),
  );

  testWidgets('shows the cover, as the card has the banner', (tester) async {
    await pump(tester, _media(banner: 'https://x/banner.jpg'));
    final picture = tester.widget<TopPicture>(find.byType(TopPicture));
    expect(picture.url, 'https://x/cover.jpg');
  });

  testWidgets('a pattern when the card has the cover, or without a title', (
    tester,
  ) async {
    await pump(tester, _media());
    expect(find.byType(FeedPattern), findsOneWidget);
    await pump(tester, null);
    expect(find.byType(FeedPattern), findsOneWidget);
  });
}
