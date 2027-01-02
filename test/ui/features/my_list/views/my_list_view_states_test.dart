import 'dart:async';

import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/my_list_screen.dart';

Future<void> _search(WidgetTester tester, String text) async {
  await tester.tap(find.bySemanticsLabel(RegExp('^Search')).first);
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), text);
  await tester.pumpAndSettle();
}

const _offline = AniListException(AniListErrorCode.offline);

void main() {
  testWidgets('each empty list has its own words, and no count of nothing', (
    tester,
  ) async {
    final (:vm, repo: _, :explored) = await pumpMyList(
      tester,
      entries: [myListEntry(1, 'Frieren', MediaListStatus.current)],
    );
    const words = {
      MediaListStatus.planning: 'Nothing planned',
      MediaListStatus.completed: 'Nothing finished yet',
      MediaListStatus.paused: 'Nothing on hold',
      MediaListStatus.dropped: 'Nothing dropped',
    };
    for (final MapEntry(key: status, value: text) in words.entries) {
      vm.setSelectedStatus(status);
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(find.text('0 titles'), findsNothing);
    }
    vm.setSelectedStatus(MediaListStatus.planning);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go to Explore'));
    expect(explored, [null]);
  });

  testWidgets('a new account is sent to Explore or to its import', (
    tester,
  ) async {
    await pumpMyList(tester);
    expect(find.text('Your list is empty'), findsOneWidget);
    expect(find.text('Go to Explore'), findsOneWidget);
    expect(find.text('Import from MyAnimeList'), findsOneWidget);
  });

  testWidgets('with nothing in progress, a planned title starts right there', (
    tester,
  ) async {
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      entries: [
        myListEntry(1, 'Mob Psycho 100', MediaListStatus.planning),
        myListEntry(2, 'Mushishi', MediaListStatus.planning),
      ],
    );
    expect(find.text('Nothing in progress'), findsOneWidget);
    expect(find.text('Pick up one of your 2 planned titles.'), findsOneWidget);
    expect(find.text('Your best pick today'), findsOneWidget);
    expect(find.text('See all 2 planned'), findsOneWidget);
    final pick = vm.bestPlanned!;
    await tester.tap(myListButton(pick.media.title.userPreferred));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(vm.findEntry(pick.mediaId)?.status, MediaListStatus.current);
    expect(find.text('Nothing in progress'), findsNothing);
    expect(find.text('Undo'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 6));
    // It stays: this is already its list.
    expect(find.text(pick.media.title.userPreferred), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('another filter takes the order anew', (tester) async {
    const genres = ['Action', 'Drama'];
    const current = MediaListStatus.current;
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      entries: [
        myListEntry(
          1,
          'Frieren',
          current,
          genres: genres,
        ).copyWith(updatedAt: 2),
        myListEntry(2, 'Monster', current, genres: genres),
      ],
    );
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    void filterBy(String genre) => vm.applyFilters(
      quickFilter: ListQuickFilter.all,
      genreFilters: {genre},
    );
    filterBy('Action');
    await tester.pumpAndSettle();
    await tester.tap(myListButton('Monster'));
    await tester.pump(const Duration(seconds: 1));
    expect(top('Monster'), greaterThan(top('Frieren')));

    filterBy('Drama');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(top('Monster'), lessThan(top('Frieren')));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a score system that comes after the list writes its mean', (
    tester,
  ) async {
    addTearDown(() => ScoreScale.set('POINT_10_DECIMAL'));
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      entries: [
        myListEntry(1, 'Monster', MediaListStatus.completed, score: 84),
        myListEntry(2, 'Frieren', MediaListStatus.completed, score: 85),
        myListEntry(3, 'Mushishi', MediaListStatus.completed, score: 84),
      ],
    );
    vm.setSelectedStatus(MediaListStatus.completed);
    await tester.pumpAndSettle();
    expect(find.textContaining('84.3'), findsOneWidget);
    ScoreScale.set('POINT_100');
    await tester.pumpAndSettle();
    expect(find.textContaining('84.3'), findsNothing);
  });

  testWidgets('what is not out yet is no pick for today', (tester) async {
    final entry = myListEntry(1, 'Frieren 3', MediaListStatus.planning);
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      entries: [
        entry.copyWith(
          media: const Media(
            id: 1,
            type: MediaType.anime,
            title: MediaTitle(userPreferred: 'Frieren 3'),
            status: 'NOT_YET_RELEASED',
          ),
        ),
      ],
    );
    vm.setSelectedStatus(MediaListStatus.planning);
    await tester.pumpAndSettle();
    expect(find.text('Frieren 3'), findsOneWidget);
    expect(find.text('Your best pick today'), findsNothing);
  });

  testWidgets('only one planned title has nothing more to see', (tester) async {
    await pumpMyList(
      tester,
      entries: [myListEntry(1, 'Mushishi', MediaListStatus.planning)],
    );
    expect(find.text('Pick up the title you planned.'), findsOneWidget);
    expect(find.textContaining('See all'), findsNothing);
  });

  for (final type in MediaType.values) {
    testWidgets('a search looks in the other ${type.name} lists', (
      tester,
    ) async {
      final (:vm, repo: _, :explored) = await pumpMyList(
        tester,
        entries: [
          myListEntry(1, 'Frieren', MediaListStatus.current, type: type),
          myListEntry(2, 'Overlord', MediaListStatus.paused, type: type),
          myListEntry(3, 'Overlord II', MediaListStatus.completed, type: type),
        ],
      );
      vm.setSelectedType(type);
      await tester.pumpAndSettle();
      await _search(tester, 'overlord');
      final list = type == MediaType.manga ? 'Reading' : 'Watching';
      expect(find.text('Nothing in $list'), findsOneWidget);
      expect(find.text('In Paused'), findsOneWidget);
      expect(find.text('In Completed'), findsOneWidget);

      // Started, it stays where it was found.
      final place = tester.getTopLeft(find.text('Overlord')).dy;
      await tester.tap(myListButton('Overlord'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(vm.findEntry(2)?.status, MediaListStatus.current);
      expect(find.text('Overlord II'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Overlord')).dy,
        moreOrLessEquals(place, epsilon: 12),
      );

      await tester.enterText(find.byType(TextField), 'bleach ');
      await tester.pumpAndSettle();
      expect(find.text('Not on your list'), findsOneWidget);
      await tester.tap(find.text('Search in Explore'));
      expect(explored, ['bleach']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('filters that hide everything are dropped, the search is not', (
    tester,
  ) async {
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      entries: [myListEntry(1, 'Frieren', MediaListStatus.current)],
    );
    await _search(tester, 'fri');
    vm.applyFilters(quickFilter: ListQuickFilter.all, genreFilters: {'Horror'});
    await tester.pumpAndSettle();
    expect(find.text('No title matches'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Frieren'), findsOneWidget);
    expect(vm.filterQuery, 'fri');
  });

  testWidgets('loading, the rows have their shape and the tabs no count', (
    tester,
  ) async {
    await pumpMyList(tester, isPending: true);
    expect(find.byType(MyListSkeleton), findsOneWidget);
    expect(find.text('Watching'), findsOneWidget);
    expect(find.text('0'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('offline without a list, it says so and tries again', (
    tester,
  ) async {
    final (vm: _, :repo, explored: _) = await pumpMyList(
      tester,
      error: _offline,
    );
    expect(find.text("Couldn't load your list"), findsOneWidget);
    expect(find.textContaining('You are offline'), findsOneWidget);
    expect(find.text('0'), findsNothing);
    repo.userListBuilder = (_, _) => [
      myListEntry(1, 'Frieren', MediaListStatus.current),
    ];
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Frieren'), findsOneWidget);
  });

  testWidgets('AniList failing is not the phone being offline', (tester) async {
    await pumpMyList(
      tester,
      error: const AniListException(AniListErrorCode.unreachable),
    );
    expect(find.textContaining('Your list is safe there'), findsOneWidget);
  });

  testWidgets('over a saved list, a strip stays until it works again', (
    tester,
  ) async {
    final entry = myListEntry(1, 'Frieren', MediaListStatus.current);
    final (:vm, :repo, explored: _) = await pumpMyList(
      tester,
      entries: [entry],
    );
    repo.userListBuilder = (_, _) => throw _offline;
    await tester.runAsync(() => vm.loadLists(forceRefresh: true));
    await tester.pumpAndSettle();
    expect(find.text('Offline. Showing saved data.'), findsOneWidget);
    expect(find.text('Frieren'), findsOneWidget);
    expect(
      tester.getSize(find.widgetWithText(TextButton, 'Retry')).height,
      greaterThanOrEqualTo(44),
    );
    final answer = repo.pendingLists[MediaType.anime] = Completer();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.text('Updating…'), findsOneWidget);
    answer.complete([entry]);
    await tester.pumpAndSettle();
    expect(find.text('Updating…'), findsNothing);
    expect(find.text('Frieren'), findsOneWidget);
  });

  testWidgets('signed out, there are no tabs', (tester) async {
    await pumpMyList(tester, signedIn: false);
    expect(find.text('Your lists live here'), findsOneWidget);
    expect(find.text('Sign in with AniList'), findsOneWidget);
    expect(find.text('Watching'), findsNothing);
  });

  testWidgets('every state survives large type', (tester) async {
    for (final error in [null, _offline]) {
      await pumpMyList(tester, textScale: 1.6, error: error);
      expect(tester.takeException(), isNull);
    }
    await pumpMyList(tester, textScale: 1.6, signedIn: false);
    expect(tester.takeException(), isNull);
    final (:vm, :repo, explored: _) = await pumpMyList(
      tester,
      textScale: 1.6,
      entries: [
        myListEntry(1, 'Mob Psycho 100', MediaListStatus.planning),
        myListEntry(2, 'Mushishi', MediaListStatus.planning),
      ],
    );
    repo.userListBuilder = (_, _) => throw _offline;
    await tester.runAsync(() => vm.loadLists(forceRefresh: true));
    await tester.pumpAndSettle();
    await _search(tester, 'mushi');
    expect(find.text('In Planning'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
