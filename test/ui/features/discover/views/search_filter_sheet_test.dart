import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/features/discover/view_models/discover_filter.dart';
import 'package:anix/ui/features/discover/views/search_filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('picking manga drops the season and the anime formats', (
    tester,
  ) async {
    DiscoverFilter? applied;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchFilterSheet(
            initialFilter: const DiscoverFilter(
              formats: ['TV', 'NOVEL'],
              season: MediaSeason.fall,
            ),
            loadTags: () async => const [],
            onApply: (filter) => applied = filter,
          ),
        ),
      ),
    );
    expect(find.text('Season'), findsOneWidget);

    await tester.tap(find.text('All').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manga').last);
    await tester.pumpAndSettle();
    expect(find.text('Season'), findsNothing);

    // Back to both, then to manga again.
    await tester.tap(find.text('Manga').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('All').last);
    await tester.pumpAndSettle();
    expect(find.text('Season'), findsOneWidget);
    await tester.tap(find.text('All').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manga').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();
    expect(applied?.type, MediaType.manga);
    expect(applied?.season, isNull);
    expect(applied?.formats, ['NOVEL']);
  });
}
