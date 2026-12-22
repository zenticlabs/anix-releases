import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_sort_menu_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../helpers/my_list_samples.dart';
import '../../../../../helpers/pump.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('picks an order, then flips it on the same row', (tester) async {
    final vm = await tester.runAsync(myListWithThreeEntries);
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: MyListSortMenuButton(viewModel: vm!),
      ),
    );
    await tester.tap(find.byTooltip('Sort by'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Watching offers its own orders only.
    expect(find.text('Score'), findsNothing);
    await tester.tap(find.text('Remaining'));
    await tester.pumpAndSettle();
    expect(vm.sortOption, ListSortOption.remaining);
    expect(vm.sortAscending, isTrue);

    await tester.tap(find.byTooltip('Sort by'));
    await tester.pumpAndSettle();
    expect(find.text('lowest'), findsOneWidget);
    await tester.tap(find.text('Remaining'));
    await tester.pumpAndSettle();
    expect(vm.sortAscending, isFalse);
    expect(find.text('highest'), findsOneWidget);
  });
}
