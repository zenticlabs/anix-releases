import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/tabs/tab_titles.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:anix/ui/features/forum/views/forum_home_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_forum_repository.dart';

Future<ForumHomeViewModel> _pump(
  WidgetTester tester,
  FakeForumRepository repository, {
  double textScale = 1.6,
}) async {
  tester.view.physicalSize = const Size(360, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final viewModel = ForumHomeViewModel(repository: repository);
  addTearDown(viewModel.dispose);
  final scroll = ScrollController();
  addTearDown(scroll.dispose);
  await viewModel.load();
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: ForumHomeView(
        viewModel: viewModel,
        titles: TabTitles(
          labels: const ['Feed', 'Forum'],
          selected: 1,
          onSelect: (_) {},
        ),
        actions: const SizedBox.shrink(),
        scrollController: scroll,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  return viewModel;
}

void main() {
  final title = Media.fromJson(const {
    'id': 7,
    'bannerImage': 'https://i.example/b.png',
  });

  testWidgets('the busiest on top, then every thread', (tester) async {
    final repository = FakeForumRepository()
      ..threads = [
        listedThread(1, replies: 1200, media: title),
        listedThread(2),
      ];
    await _pump(tester, repository);
    expect(find.text('Trending'), findsOneWidget);
    expect(find.text('Thread 1'), findsNWidgets(2));
    expect(find.text('1,200 replies'), findsOneWidget);
    expect(find.textContaining('replier2 '), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('searches only when confirmed', (tester) async {
    final repository = FakeForumRepository()..threads = [listedThread(1)];
    await _pump(tester, repository);
    await tester.enterText(find.byType(TextField), 'calm');
    await tester.pump(const Duration(seconds: 2));
    expect(repository.searched, hasLength(1));
    repository.threads = const [];
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(repository.searched.last.search, 'calm');
    expect(find.text('No discussion found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('picks an order and a category', (tester) async {
    final repository = FakeForumRepository()..threads = [listedThread(1)];
    final viewModel = await _pump(tester, repository, textScale: 1);
    await tester.tap(find.byTooltip('Sort and filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('News').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();
    expect(viewModel.category, ForumCategory.news);
    expect(viewModel.sort, ForumThreadSort.recent);

    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(viewModel.category, isNull);
  });

  testWidgets('says why it did not load', (tester) async {
    final repository = FakeForumRepository()
      ..error = const AniListException(AniListErrorCode.offline);
    await _pump(tester, repository);
    expect(find.text('Could not load the forum'), findsOneWidget);
    repository
      ..error = null
      ..threads = [listedThread(1)];
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Thread 1'), findsOneWidget);
  });
}
