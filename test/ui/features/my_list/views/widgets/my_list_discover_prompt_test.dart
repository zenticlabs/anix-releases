import 'package:anix/ui/features/my_list/views/widgets/my_list_discover_prompt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void open() {}

  group('MyListDiscoverPrompt.maybe', () {
    test('shows under a short, unfiltered list', () {
      expect(
        MyListDiscoverPrompt.maybe(
          onOpenExplore: open,
          entryCount: MyListDiscoverPrompt.maxEntries,
          isFiltering: false,
        ),
        isNotNull,
      );
    });

    test('hides for long or filtered lists, or without Explore', () {
      expect(
        MyListDiscoverPrompt.maybe(
          onOpenExplore: open,
          entryCount: MyListDiscoverPrompt.maxEntries + 1,
          isFiltering: false,
        ),
        isNull,
      );
      expect(
        MyListDiscoverPrompt.maybe(
          onOpenExplore: open,
          entryCount: 1,
          isFiltering: true,
        ),
        isNull,
      );
      expect(
        MyListDiscoverPrompt.maybe(
          onOpenExplore: null,
          entryCount: 1,
          isFiltering: false,
        ),
        isNull,
      );
    });
  });

  testWidgets('the button opens Explore', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MyListDiscoverPrompt(onOpenExplore: () => opened++),
        ),
      ),
    );
    await tester.tap(find.text('Go to Explore'));
    expect(opened, 1);
  });
}
