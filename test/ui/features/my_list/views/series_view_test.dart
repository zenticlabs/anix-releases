import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/series_groups_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_view.dart';
import 'package:anix/ui/features/my_list/views/series_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/series_samples.dart';

void main() {
  Future<FakeMediaRepository> openPage(
    WidgetTester tester, {
    SeriesLinks? links,
  }) async {
    final auth = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    final repo = FakeMediaRepository()
      ..seriesLinks = links ?? apothecaryLinks()
      ..userListBuilder = (_, type) =>
          type == MediaType.anime ? apothecaryList() : const [];
    late MyListViewModel list;
    late SeriesGroupsViewModel groups;
    await tester.runAsync(() async {
      await auth.signInWithToken(token: 'tok');
      list = MyListViewModel(mediaRepository: repo, authViewModel: auth);
      groups = SeriesGroupsViewModel(
        list: list,
        mediaRepository: repo,
        authViewModel: auth,
      );
      await list.loadLists();
      list.setSelectedStatus(MediaListStatus.completed);
      await pumpEventQueue();
    });
    await tester.pumpWidget(
      InheritedProvider<SeriesGroupsViewModel>.value(
        value: groups,
        child: withProviders(
          authViewModel: auth,
          mediaRepository: repo,
          myListViewModel: list,
          child: MaterialApp(
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              minScaleFactor: 1.6,
              maxScaleFactor: 1.6,
              child: child!,
            ),
            home: MyListView(
              viewModel: list,
              authViewModel: auth,
              seriesGroups: groups,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Cowboy Bebop'), findsOneWidget);
    expect(find.text('The Apothecary Diaries Season 2'), findsNothing);

    await tester.tap(find.text('The Apothecary Diaries'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SeriesView), findsOneWidget);
    expect(tester.takeException(), isNull);
    return repo;
  }

  testWidgets('a page without extras closes without errors', (tester) async {
    final links = apothecaryLinks();
    await openPage(
      tester,
      links: SeriesLinks(
        pairs: links.pairs,
        asked: links.asked,
        linked: links.linked,
      ),
    );
    Navigator.of(tester.element(find.byType(SeriesView))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(SeriesView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a series card opens its page, where the film can be planned', (
    tester,
  ) async {
    final repo = await openPage(tester);
    await tester.scrollUntilVisible(
      find.text('Plan'),
      120,
      scrollable: find
          .descendant(
            of: find.byType(SeriesView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Plan'));
    await tester.pump();
    await tester.tap(find.text('Plan'));
    await tester.pump();
    expect(repo.saveCalls, 1);
    await tester.pump(const Duration(seconds: 6));

    // What else there is stays closed until asked for.
    final page = find
        .descendant(
          of: find.byType(SeriesView),
          matching: find.byType(Scrollable),
        )
        .first;
    final header = find.text('See all (1)');
    await tester.scrollUntilVisible(header, 120, scrollable: page);
    expect(find.text('Junior High'), findsNothing);
    await tester.tap(header);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // The scroll starts on one frame and ends on another.
    await tester.pump(const Duration(seconds: 1));
    // The page came up by itself to show it.
    expect(find.text('Junior High').hitTestable(), findsOneWidget);
    expect(find.textContaining('Spin-off'), findsOneWidget);

    // They fold away instead of vanishing, and may be opened again halfway.
    final extra = find.text('Junior High');
    await tester.tap(find.text('Show less'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(extra, findsOneWidget);
    await tester.tap(find.text('See all (1)'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(extra.hitTestable(), findsOneWidget);
    await tester.tap(find.text('Show less'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(extra, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
