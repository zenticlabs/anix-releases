import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/profile/views/default_order_settings_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/my_list_samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('picks a list default among that list\'s orders', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final vm = (await tester.runAsync(myListWithThreeEntries))!;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.6),
          ),
          child: DefaultOrderSettingsView(viewModel: vm),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    // What each list opens in: All and Planning, Completed, the other three.
    expect(find.text('Recommended'), findsNWidgets(2));
    expect(find.text('Updated'), findsNWidgets(3));

    await tester.tap(find.text('Paused'));
    await tester.pumpAndSettle();
    // The orders of the list's own filter sheet, and none of another list's.
    expect(find.text('Next episode'), findsNothing);
    await tester.tap(find.text('Score'));
    await tester.pumpAndSettle();
    expect(vm.defaultSortFor(MediaListStatus.paused), ListSortOption.score);
  });
}
