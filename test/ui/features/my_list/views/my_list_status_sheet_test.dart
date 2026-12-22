import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/my_list/views/my_list_status_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/my_list_samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('picks a status at 1.6x', (tester) async {
    final vm = await tester.runAsync(myListWithThreeEntries);
    await tester.pumpWidget(
      openerForTest(
        (context) => showListStatusSheet(context: context, viewModel: vm!),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(vm!.selectedStatus, MediaListStatus.completed);
  });

  testWidgets('shows Rewatching and their own lists', (tester) async {
    final vm = await tester.runAsync(myListWithThreeEntries);
    await tester.pumpWidget(
      openerForTest(
        (context) => showListStatusSheet(context: context, viewModel: vm!),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Rewatching'), findsOneWidget);
    await tester.tap(find.text('Classics'));
    await tester.pumpAndSettle();
    expect(vm!.customList, 'Classics');
  });
}
