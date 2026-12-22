import 'package:anix/data/repositories/search_history_repository.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_search_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../helpers/fake_media_repository.dart';

void main() {
  late DiscoverViewModel vm;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'anix_recent_searches': ['frieren', 'one piece'],
    });
    vm = DiscoverViewModel(
      mediaRepository: FakeMediaRepository(),
      searchHistoryRepository: SearchHistoryRepository(
        storage: AuthStorageService(),
      ),
    );
    await vm.loadRecentSearches();
  });

  tearDown(() => vm.dispose());

  Future<void> pumpPanel(
    WidgetTester tester, {
    required String text,
    double textScale = 1,
    ValueChanged<String>? onSearch,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(
            body: DiscoverSearchPanel(
              viewModel: vm,
              text: text,
              onSearch: onSearch ?? (_) {},
              onOpenMedia: (_) {},
              onOpenCharacter: (_) {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('empty field lists recent searches, tap searches again', (
    tester,
  ) async {
    String? searched;
    await pumpPanel(tester, text: '', onSearch: (q) => searched = q);
    expect(find.text('Recent searches'), findsOneWidget);
    await tester.tap(find.text('one piece'));
    expect(searched, 'one piece');

    await tester.tap(find.byTooltip('Remove from history').first);
    await tester.pump();
    expect(vm.recentSearches, ['one piece']);
  });

  testWidgets('typing offers to see all results', (tester) async {
    String? searched;
    await pumpPanel(tester, text: 'frier', onSearch: (q) => searched = q);
    await tester.tap(find.text('See all results for "frier"'));
    expect(searched, 'frier');
  });

  testWidgets('survives 1.6x text scale', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpPanel(tester, text: '', textScale: 1.6);
    expect(tester.takeException(), isNull);
    await pumpPanel(tester, text: 'a long search text', textScale: 1.6);
    expect(tester.takeException(), isNull);
  });
}
