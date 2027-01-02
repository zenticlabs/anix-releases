import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_page.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/tabs/tab_titles.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:anix/ui/features/forum/views/forum_home_view.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_conversation_card.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_pills.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_forum_repository.dart';

Future<ForumHomeViewModel> _pump(
  WidgetTester tester,
  FakeForumRepository repository, {
  double textScale = 1.6,
  bool canFollow = false,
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
        pills: ForumPills(page: SocialPage.aniListForum, onSelect: (_) {}),
        actions: const SizedBox.shrink(),
        scrollController: scroll,
        canFollow: canFollow,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  return viewModel;
}

/// The search and its filters wait behind the button of the top.
Future<void> _openSearch(WidgetTester tester) async {
  expect(find.byType(TextField), findsNothing);
  await tester.tap(find.byTooltip('Search the forum'));
  await tester.pumpAndSettle();
}

void main() {
  final title = Media.fromJson(const {
    'id': 7,
    'bannerImage': 'https://i.example/b.png',
    'coverImage': {'large': 'https://i.example/c.png'},
  });

  testWidgets('the episodes on top, then the conversations', (tester) async {
    final repository = FakeForumRepository()
      ..threads = [
        releaseThread(1, replies: 1200, media: title),
        listedThread(2, excerpt: 'How it begins'),
      ];
    await _pump(tester, repository);
    expect(find.text('Episodes of the week'), findsOneWidget);
    expect(find.text('Work 1'), findsOneWidget);
    expect(find.text('Ep. 3'), findsOneWidget);
    // The pills start at the page's edge, not in its middle.
    expect(tester.getTopLeft(find.text('AniList')).dx, lessThan(60));
    expect(find.text('1,200 replies'), findsOneWidget);
    expect(find.byType(ForumConversationCard), findsOneWidget);
    expect(find.text('How it begins'), findsOneWidget);
    expect(find.textContaining('replier2, '), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('searches only when confirmed', (tester) async {
    final repository = FakeForumRepository()..threads = [listedThread(1)];
    await _pump(tester, repository);
    await _openSearch(tester);
    await tester.enterText(find.byType(TextField), 'calm');
    await tester.pump(const Duration(seconds: 2));
    expect(repository.searched, hasLength(1));
    repository.threads = const [];
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(repository.searched.last.search, 'calm');
    expect(find.text('No discussion found'), findsOneWidget);

    // Closing it brings the whole forum back.
    repository.threads = [listedThread(1)];
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(repository.searched.last.search, isEmpty);
    expect(find.byType(TextField), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('picks an order', (tester) async {
    final repository = FakeForumRepository()..threads = [listedThread(1)];
    final viewModel = await _pump(tester, repository, textScale: 1);
    await _openSearch(tester);
    await tester.tap(find.byTooltip('Sort and filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Latest replies').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('New discussions').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();
    expect(viewModel.sort, ForumThreadSort.newest);
  });

  testWidgets('a tab shows one category, under the same covers', (
    tester,
  ) async {
    final repository = FakeForumRepository()
      ..threads = [releaseThread(1, media: title), listedThread(2)];
    final viewModel = await _pump(tester, repository);
    Finder tab(String label) =>
        find.descendant(of: find.byType(TabBar), matching: find.text(label));
    expect(tab('Episodes and chapters'), findsNothing);
    final place = tester.getTopLeft(find.byType(TabBar));
    repository.threads = const [];
    await tester.ensureVisible(tab('News'));
    await tester.pumpAndSettle();
    await tester.tap(tab('News'));
    await tester.pumpAndSettle();
    expect(viewModel.category, ForumCategory.news);
    expect(repository.searched.last.category, ForumCategory.news);
    // An empty one is no dead end, and nothing over the tabs moves.
    expect(find.text('No discussion found'), findsOneWidget);
    expect(find.text('Episodes of the week'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(TabBar)), place);

    repository.threads = [listedThread(2)];
    await tester.ensureVisible(tab('All'));
    await tester.pumpAndSettle();
    await tester.tap(tab('All'));
    await tester.pumpAndSettle();
    expect(viewModel.category, isNull);
    expect(find.text('Thread 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a card has its category, and a cover when it has a title', (
    tester,
  ) async {
    final repository = FakeForumRepository()
      ..threads = [listedThread(1, media: title), listedThread(2)];
    final viewModel = await _pump(tester, repository);
    Finder inRow(int id, Finder what) =>
        find.descendant(of: find.byKey(ValueKey(id)).last, matching: what);
    expect(inRow(1, find.text('News')), findsOneWidget);
    // The face and the cover; the face alone.
    expect(inRow(1, find.byType(MediaCover)), findsNWidgets(2));
    expect(inRow(2, find.byType(MediaCover)), findsOneWidget);

    // Under its own tab it would say the same on every row.
    await viewModel.show(
      sort: ForumThreadSort.recent,
      category: ForumCategory.news,
    );
    await tester.pumpAndSettle();
    expect(inRow(1, find.text('News')), findsNothing);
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

  testWidgets('what is found comes up to the search row', (tester) async {
    final repository = FakeForumRepository()
      ..threads = [for (var id = 1; id < 40; id++) listedThread(id)];
    await _pump(tester, repository, textScale: 1);
    await _openSearch(tester);
    final search = find.byType(TextField);
    expect(tester.getTopLeft(search).dy, greaterThan(150));
    await tester.enterText(search, 'calm');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(search).dy, lessThan(40));
    expect(find.text('Results'), findsOneWidget);
    expect(find.text('Thread 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('only who is signed in filters by what they follow', (
    tester,
  ) async {
    final repository = FakeForumRepository()..threads = [listedThread(1)];
    final viewModel = await _pump(
      tester,
      repository,
      textScale: 1,
      canFollow: true,
    );
    await _openSearch(tester);
    await tester.tap(find.byTooltip('Sort and filter'));
    await tester.pumpAndSettle();
    // Two options flip with a tap; the other "All" is the category's tab.
    await tester.tap(find.text('All').last);
    await tester.pumpAndSettle();
    repository.threads = const [];
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();
    expect(viewModel.onlyFollowed, isTrue);
    expect(find.text("You don't follow any discussion"), findsOneWidget);
    repository.threads = [listedThread(1)];
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(viewModel.onlyFollowed, isFalse);
    expect(tester.takeException(), isNull);
  });
}
