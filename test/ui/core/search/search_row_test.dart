import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/search/search_row.dart';
import 'package:anix/ui/core/widgets/media_type_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/pump.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('counts its filters and clears the text', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final typed = <String>[];
    var opened = 0;
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: SearchRow(
          controller: controller,
          hintText: 'Search anime...',
          onChanged: typed.add,
          type: MediaType.anime,
          onTypeChanged: (_) {},
          filterCount: 2,
          onFilters: () => opened++,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(MediaTypeSelector), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'frieren');
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(typed, ['frieren', '']);
    expect(controller.text, isEmpty);

    final filters = find.byTooltip('Sort and filter');
    expect(tester.getSize(filters).shortestSide, greaterThanOrEqualTo(44));
    await tester.tap(filters);
    expect(opened, 1);
  });
}
