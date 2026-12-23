import 'package:anix/domain/models/media_standing.dart';
import 'package:anix/ui/features/discover/view_models/discover_browse_view_model.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_tags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('a genre and a tag open their titles, with room to tap', (
    tester,
  ) async {
    final opened = <(DiscoverBrowseKind, String)>[];
    await tester.pumpWidget(
      wrapCardForTest(
        child: MediaDetailTags(
          genres: const ['Drama'],
          tags: const [MediaTag(name: 'Pirates', rank: 98)],
          accent: Colors.orange,
          onOpen: (kind, name) => opened.add((kind, name)),
        ),
      ),
    );
    await tester.tap(find.text('Drama'));
    // Between the rows, just outside of the pill.
    final pill = tester.getRect(
      find.ancestor(
        of: find.textContaining('Pirates'),
        matching: find.byType(InkWell),
      ),
    );
    await tester.tapAt(pill.topCenter - const Offset(0, 3));
    expect(opened, [
      (DiscoverBrowseKind.genre, 'Drama'),
      (DiscoverBrowseKind.tag, 'Pirates'),
    ]);
  });
}
