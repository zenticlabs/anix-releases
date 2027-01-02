import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_moment_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/series_groups_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_view.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_part_heading.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_rows.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_cell.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_part.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_year_heading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/fake_auth.dart';
import '../../../../../helpers/fake_media_repository.dart';
import '../../../../../helpers/my_list_samples.dart';
import '../../../../../helpers/series_samples.dart';

typedef _Screen = ({MyListViewModel vm, FakeMediaRepository repo});

/// Completed, with the Apothecary Diaries in one row.
Future<_Screen> _pump(
  WidgetTester tester, {
  List<MediaListEntry>? entries,
  double textScale = 1,
  bool still = false,
  ListViewMode layout = ListViewMode.list,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = AuthViewModel(
    authRepository: FakeAuthRepository(),
    enableDeepLinks: false,
  );
  addTearDown(auth.dispose);
  final (:vm, :repo) = (await tester.runAsync(() async {
    await auth.signInWithToken(token: 'tok');
    return myListOf(entries ?? apothecaryList());
  }))!;
  repo
    ..seriesLinks = apothecaryLinks()
    ..savedMedia = {apothecaryFilm.id: apothecaryFilm};
  final groups = SeriesGroupsViewModel(
    list: vm,
    mediaRepository: repo,
    authViewModel: auth,
  );
  addTearDown(groups.dispose);
  final moves = ListMoves(vm);
  addTearDown(moves.dispose);
  final moments = ListMomentViewModel(vm, now: () => DateTime(2026, 1, 20));
  addTearDown(moments.dispose);
  vm
    ..setViewMode(layout)
    ..setSelectedStatus(MediaListStatus.completed);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: still,
        ),
        child: child!,
      ),
      home: MyListView(
        viewModel: vm,
        moves: moves,
        moments: moments,
        authViewModel: auth,
        onOpenExplore: (_) {},
        seriesGroups: groups,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (vm: vm, repo: repo);
}

final _row = find.byType(MyListSeriesRow);
final _parts = find.byType(MyListSeriesPart);
final _title = find.text('The Apothecary Diaries').first;

void main() {
  testWidgets('a series is one row that opens its titles under it', (
    tester,
  ) async {
    await _pump(tester);
    expect(_row, findsOneWidget);
    expect(find.byType(MyListRow), findsOneWidget);
    expect(find.textContaining('3 seasons'), findsOneWidget);
    expect(find.text('1 to watch'), findsOneWidget);
    expect(_parts, findsNothing);

    await tester.tap(_title);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(_parts, findsNWidgets(4));
    expect(find.text('Season 2'), findsOneWidget);
    expect(find.text('The Apothecary Diaries Movie'), findsOneWidget);
    // In the order they came out, the words in the column of the names.
    expect(
      tester.getTopLeft(find.text('Season 2')).dy,
      lessThan(tester.getTopLeft(find.text('Season 3')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Season 2')).dx,
      tester.getTopLeft(_title).dx,
    );

    await tester.tap(_title);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(_parts, findsNothing);
  });

  testWidgets('turned back halfway, it closes', (tester) async {
    await _pump(tester);
    await tester.tap(_title);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(_title);
    await tester.pumpAndSettle();
    expect(_parts, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without motion it is just open', (tester) async {
    await _pump(tester, still: true);
    await tester.tap(_title);
    await tester.pump();
    await tester.pump();
    expect(_parts, findsNWidgets(4));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('what opens past the end comes up, and its row stays in sight', (
    tester,
  ) async {
    final (:vm, repo: _) = await _pump(
      tester,
      entries: [
        for (var id = 40; id < 45; id++)
          seriesEntry(seriesMedia(id, 'Title $id'), score: 10),
        ...apothecaryList(),
      ],
    );
    // The series last, under the best scored.
    vm.setSortOption(ListSortOption.score);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      _row,
      100,
      scrollable: find.descendant(
        of: find.byType(MyListRows),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(_title).dy;
    await tester.tap(_title);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(_title).dy, lessThan(before));
    expect(_title.hitTestable(), findsOneWidget);
    expect(
      find.text('The Apothecary Diaries Movie').hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a missing title is planned from the row and taken back', (
    tester,
  ) async {
    final (:vm, :repo) = await _pump(tester);
    await tester.tap(_title);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Plan'));
    await tester.pumpAndSettle();
    final plan = find.bySemanticsLabel(RegExp('^Add The Apothecary'));
    expect(tester.getSize(plan).height, greaterThanOrEqualTo(44));
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(vm.findEntry(4)!.status, MediaListStatus.planning);
    expect(find.text('Plan'), findsNothing);
    expect(find.text('1 to watch'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(repo.deletedEntries, [99]);
    expect(find.text('Plan'), findsOneWidget);
    expect(find.text('1 to watch'), findsOneWidget);
  });

  testWidgets('refused by AniList, it can be planned again', (tester) async {
    final (vm: _, :repo) = await _pump(tester);
    await tester.tap(_title);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Plan'));
    await tester.pumpAndSettle();
    repo.failNextSave = true;
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Plan'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('under the year of its last title, which heads only once', (
    tester,
  ) async {
    MediaListEntry finished(Media media, int year) => seriesEntry(
      media,
    ).copyWith(completedAt: FuzzyDate(year: year, month: 3, day: 1));
    final (:vm, repo: _) = await _pump(
      tester,
      entries: [
        finished(apothecary[1], 2026),
        finished(seriesMedia(50, 'Overlord'), 2025),
        finished(apothecary[0], 2024),
        finished(seriesMedia(51, 'Trigun'), 2024),
      ],
    );
    expect(vm.sortOption, ListSortOption.completion);
    expect(find.byType(MyListYearHeading), findsNWidgets(3));
    expect(
      tester.getTopLeft(_row).dy,
      lessThan(tester.getTopLeft(find.text('Overlord')).dy),
    );
  });

  testWidgets('in All by parts, a series is one row but several titles', (
    tester,
  ) async {
    final (:vm, repo: _) = await _pump(
      tester,
      entries: [
        ...apothecaryList(),
        // Its best season has 9.5, but the row shows less than this.
        seriesEntry(seriesMedia(61, 'Monster'), score: 9.4),
        seriesEntry(seriesMedia(60, 'Trigun'), status: MediaListStatus.dropped),
      ],
    );
    vm
      ..setSelectedStatus(null)
      ..setSortOption(ListSortOption.recommended);
    await tester.pumpAndSettle();
    expect(_row, findsOneWidget);
    expect(
      tester
          .widget<MyListPartHeading>(find.byType(MyListPartHeading).first)
          .count,
      5,
    );
    expect(
      tester.getTopLeft(find.text('Monster')).dy,
      lessThan(tester.getTopLeft(_row).dy),
    );
    expect(
      tester.getTopLeft(_row).dy,
      lessThan(tester.getTopLeft(find.text('Trigun')).dy),
    );
  });

  testWidgets('it survives large type', (tester) async {
    await _pump(tester, textScale: 1.6);
    await tester.tap(_title);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('in the grid its titles open under the line it is in', (
    tester,
  ) async {
    await _pump(tester, layout: ListViewMode.grid);
    final cell = find.byType(MyListSeriesCell);
    final other = find.byType(MyListRow);
    expect(cell, findsOneWidget);
    expect(tester.getTopLeft(cell).dy, tester.getTopLeft(other).dy);
    await tester.tap(cell);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(_parts, findsNWidgets(4));
    expect(tester.getTopLeft(cell).dy, tester.getTopLeft(other).dy);
    expect(
      tester.getTopLeft(_parts.first).dy,
      greaterThan(tester.getBottomLeft(cell).dy),
    );
    // Its name is over them too.
    expect(find.text('The Apothecary Diaries'), findsNWidgets(2));
    await tester.tap(cell);
    await tester.pumpAndSettle();
    expect(_parts, findsNothing);
  });

  testWidgets('a compact series says one thing more', (tester) async {
    await _pump(tester, layout: ListViewMode.compact);
    expect(find.textContaining('1 to watch'), findsOneWidget);
    expect(find.textContaining('3 seasons'), findsNothing);
    await tester.tap(_row);
    await tester.pumpAndSettle();
    expect(_parts, findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });
}
