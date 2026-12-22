import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/features/my_list/views/my_list_filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/my_list_samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('sets the layout and leaves a genre out', (tester) async {
    final vm = await tester.runAsync(myListWithThreeEntries);
    await tester.pumpWidget(
      openerForTest(
        (context) => showMyListFilterSheet(context: context, viewModel: vm!),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Sort by'), findsNothing);

    await tester.tap(find.text('List'));
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text('Genres'),
          matching: find.byType(LabeledField),
        ),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Four genres: short enough to go without a search box.
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Horror').last);
    await tester.pump();
    await tester.tap(find.text('Horror').last);
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('without Horror'), findsOneWidget);

    await tester.tap(find.text('Show 2 titles'));
    await tester.pumpAndSettle();
    expect(vm!.viewMode, ListViewMode.grid);
    expect(vm.genreFilters, isEmpty);
    expect(vm.excludedGenres, {'Horror'});
  });
}
