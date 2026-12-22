import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_following_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

FollowingMediaGroup _group(int id, {int progress = 11, bool viewer = false}) {
  const bob = SocialUserSummary(id: 2, name: 'Bob');
  return FollowingMediaGroup(
    media: Media(
      id: id,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: 'Title $id'),
    ),
    entries: [
      FollowingMediaEntry(
        id: id,
        user: bob,
        status: MediaListStatus.current,
        progress: progress,
        score: 0,
        updatedAt: 1,
      ),
    ],
    latestUpdatedAt: 1,
    includesViewer: viewer,
  );
}

void main() {
  Future<void> pump(
    WidgetTester tester, {
    double textScale = 1,
    ValueChanged<int>? onSettled,
  }) => tester.pumpWidget(
    wrapCardForTest(
      textScale: textScale,
      child: CustomScrollView(
        slivers: [
          FeedFollowingSection(
            followingUsers: const [SocialUserSummary(id: 2, name: 'Bob')],
            watchingGroups: [
              _group(1, viewer: true),
              _group(2),
              _group(3, progress: 0),
            ],
            onAddUser: () {},
            onOpenUser: (_) {},
            onOpenMedia: (_) {},
            onWatchingSettled: onSettled,
          ),
        ],
      ),
    ),
  );

  testWidgets('each banner says who follows it and where they are', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('You and Bob'), findsOneWidget);

    await tester.drag(
      find.text('Title 1'),
      const Offset(-300, 0),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('Bob • Ep. 11'), findsOneWidget);

    await tester.drag(
      find.text('Title 2'),
      const Offset(-600, 0),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('Bob • About to start'), findsOneWidget);
  });

  testWidgets('tells which card is in front once it stops', (tester) async {
    final settled = <int>[];
    await pump(tester, onSettled: settled.add);
    await tester.drag(
      find.text('Title 1'),
      const Offset(-300, 0),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(settled.last, 1);
    await tester.drag(
      find.text('Title 2'),
      const Offset(-900, 0),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(settled.last, 2);
  });

  testWidgets('fits large text', (tester) async {
    await pump(tester, textScale: 1.6);
    expect(tester.takeException(), isNull);
  });
}
