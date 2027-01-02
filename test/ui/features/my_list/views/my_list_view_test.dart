import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/l10n/app_localizations_en.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_moment_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_view.dart';
import 'package:anix/ui/features/my_list/views/title_sheet.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_cell.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_finished_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_follow.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_moment.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_step_button.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_texts.dart';
import 'package:anix/ui/features/profile/view_models/account_options_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_account_options_repository.dart';
import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/my_list_samples.dart';
import '../../../../helpers/my_list_screen.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/sample_entries.dart';

/// The day the list is opened on, and one before it.
final _today = DateTime(2026, 1, 20);
final _yesterday = DateTime(2026, 1, 19).millisecondsSinceEpoch ~/ 1000;

MediaListEntry _titled(
  MediaListEntry entry,
  String name, {
  AiringEpisode? next,
  int updatedAt = 0,
}) => entry.copyWith(
  updatedAt: updatedAt == 0 ? 0 : _yesterday + updatedAt,
  media: Media(
    id: entry.mediaId,
    type: entry.media.type,
    title: MediaTitle(userPreferred: name),
    status: next == null ? 'FINISHED' : 'RELEASING',
    episodes: entry.media.episodes,
    duration: 24,
    nextAiringEpisode: next,
  ),
);

int _inDays(int days) =>
    DateTime.now().add(Duration(days: days)).millisecondsSinceEpoch ~/ 1000;

List<MediaListEntry> _sample() => [
  _titled(
    sampleEntry(id: 1, progress: 12, episodes: 28),
    'Frieren',
    updatedAt: 9,
  ),
  _titled(
    sampleEntry(id: 2, progress: 10, episodes: null),
    'One Piece',
    updatedAt: 8,
    next: AiringEpisode(airingAt: _inDays(3), episode: 13),
  ),
  _titled(
    sampleEntry(id: 3, episodes: 12),
    'Black Clover',
    updatedAt: 7,
    next: AiringEpisode(airingAt: _inDays(2), episode: 5),
  ),
  _titled(
    sampleEntry(id: 4, progress: 0, status: MediaListStatus.planning),
    'Mob Psycho 100',
  ),
  _titled(
    sampleEntry(id: 5, progress: 13, status: MediaListStatus.completed),
    'Cowboy Bebop',
  ),
];

Future<MyListViewModel> _pump(
  WidgetTester tester, {
  List<MediaListEntry>? entries,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = AuthViewModel(
    authRepository: FakeAuthRepository(),
    enableDeepLinks: false,
  );
  addTearDown(auth.dispose);
  final (:vm, repo: _) = (await tester.runAsync(() async {
    await auth.signInWithToken(token: 'tok');
    return myListOf(entries ?? _sample());
  }))!;
  final moves = ListMoves(vm);
  addTearDown(moves.dispose);
  final moments = ListMomentViewModel(vm, now: () => _today);
  addTearDown(moments.dispose);
  final accountOptions = AccountOptionsViewModel(
    repository: MemoryAccountOptionsRepository(),
    authViewModel: auth,
  );
  addTearDown(accountOptions.dispose);
  await tester.pumpWidget(
    withProviders(
      authViewModel: auth,
      myListViewModel: vm,
      listMoves: moves,
      accountOptionsViewModel: accountOptions,
      child: MaterialApp(
        theme: AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: MyListView(
          viewModel: vm,
          moves: moves,
          moments: moments,
          authViewModel: auth,
          onOpenExplore: (_) {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return vm;
}

Finder _button(String name) => find.descendant(
  of: find.ancestor(of: find.text(name), matching: find.byType(MyListRow)),
  matching: find.byType(MyListStepButton),
);

void main() {
  testWidgets('says where each title is, and how much of the list is left', (
    tester,
  ) async {
    await _pump(tester);
    // 16 of Frieren, 2 of One Piece and 8 of Black Clover.
    expect(find.text('26 episodes remaining'), findsOneWidget);
    expect(find.text('16 episodes left'), findsOneWidget);
    expect(find.text('2 to watch'), findsOneWidget);
    expect(find.text('Next in 2 days'), findsOneWidget);
    expect(
      tester.widget<MyListRow>(find.byType(MyListRow).first).isLarge,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the line about the list shows its end and leaves with it', (
    tester,
  ) async {
    final vm = await _pump(
      tester,
      entries: [
        for (var id = 1; id <= 20; id++)
          _titled(
            sampleEntry(
              id: id,
              progress: 60,
              episodes: 60,
              status: MediaListStatus.completed,
            ),
            'Title $id',
          ),
      ],
    );
    vm.setSelectedStatus(MediaListStatus.completed);
    await tester.pumpAndSettle();
    final line = find.text('480 hours watched  •  Mean 8.5');
    final words = tester.renderObject<RenderParagraph>(
      find.descendant(of: line, matching: find.byType(RichText)),
    );
    expect(words.didExceedMaxLines, isFalse);
    expect(
      tester.getTopLeft(line).dy,
      greaterThan(tester.getBottomLeft(find.text('Completed')).dy),
    );
    // Anime and Manga stand in the middle of the buttons beside them.
    expect(
      tester.getCenter(find.text('Anime')).dy,
      moreOrLessEquals(
        tester.getCenter(find.byTooltip('Search anime...')).dy,
        epsilon: 0.6,
      ),
    );
    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(line.hitTestable(), findsNothing);
    expect(find.text('Completed').hitTestable(), findsOneWidget);
  });

  testWidgets('searching and filtering, the line tells what is found', (
    tester,
  ) async {
    final vm = await _pump(tester);
    final first = tester.getTopLeft(find.byType(MyListRow).first).dy;
    vm.setQuickFilter(ListQuickFilter.releasing);
    await tester.pumpAndSettle();
    expect(find.text('2 titles'), findsOneWidget);
    expect(find.text('26 episodes remaining'), findsNothing);
    expect(tester.getTopLeft(find.byType(MyListRow).first).dy, first);
    final filter = find.bySemanticsLabel(RegExp('^Remove '));
    expect(tester.getSize(filter).height, greaterThanOrEqualTo(44));
    // One filter is its own way out.
    expect(find.text('Clear'), findsNothing);
    // At the very top of its place, under the tab.
    await tester.tapAt(tester.getRect(filter).topCenter + const Offset(0, 2));
    await tester.pumpAndSettle();
    expect(find.text('26 episodes remaining'), findsOneWidget);
    await tester.tap(find.byTooltip('Search anime...'));
    await tester.pumpAndSettle();
    expect(find.text('26 episodes remaining'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'one');
    await tester.pumpAndSettle();
    expect(find.text('1 title'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('0 titles'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('planned manga say how much there is to read', (tester) async {
    MediaListEntry planned(int id, int? chapters) => MediaListEntry(
      id: id,
      mediaId: id,
      status: MediaListStatus.planning,
      score: 0,
      progress: 0,
      media: Media(
        id: id,
        type: MediaType.manga,
        title: MediaTitle(userPreferred: 'Manga $id'),
        chapters: chapters,
      ),
    );
    final entries = [planned(1, 100), planned(2, null), planned(3, 16)];
    final vm = await _pump(tester, entries: entries);
    final l10n = AppLocalizationsEn();
    vm
      ..setSelectedType(MediaType.manga)
      ..setSelectedStatus(MediaListStatus.planning);
    expect(myListSummary(l10n, vm), '116 chapters to read');
    await tester.pumpAndSettle();
  });

  testWidgets('marking and searching survive large type', (tester) async {
    await _pump(tester, textScale: 1.6);
    expect(tester.takeException(), isNull);
    await tester.tap(_button('Frieren'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Search anime...'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'one');
    await tester.pumpAndSettle();
    expect(find.byType(MyListRow), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(ListMoves.undoTime);
  });

  testWidgets('the button has the progress only for a known end', (
    tester,
  ) async {
    await _pump(tester);
    double? progress(String name) =>
        tester.widget<MyListStepButton>(_button(name)).progress;
    expect(progress('Frieren'), isNotNull);
    expect(progress('One Piece'), isNull);
  });

  testWidgets('a marked episode can be taken back, and its row stays', (
    tester,
  ) async {
    final vm = await _pump(tester);
    await tester.tap(_button('One Piece'));
    await tester.pumpAndSettle();
    expect(vm.findEntry(502)!.progress, 11);
    expect(
      tester.getTopLeft(find.text('Frieren')).dy,
      lessThan(tester.getTopLeft(find.text('One Piece')).dy),
    );
    // Beside the words, as a finger does.
    await tester.tapAt(
      tester.getRect(find.text('Undo')).bottomCenter + const Offset(0, 8),
    );
    await tester.pumpAndSettle();
    expect(vm.findEntry(502)!.progress, 10);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('a finished title flies to its tab and leaves', (tester) async {
    await _pump(
      tester,
      entries: [
        _titled(sampleEntry(id: 1, progress: 12), 'Frieren', updatedAt: 9),
        _titled(sampleEntry(id: 2), 'Overlord', updatedAt: 8),
      ],
    );
    await tester.tap(_button('Frieren'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Completed'), findsNWidgets(2));
    final tab = tester.getCenter(find.text('Completed').first).dy;
    await tester.pump(ListMoves.crossTime);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(FinishCross), findsOneWidget);
    expect(find.text('Frieren'), findsOneWidget);
    // Its line says so until the row is gone.
    for (var t = 0; t < 12; t++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('of 13'), findsOneWidget, reason: '$t');
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Frieren'), findsNothing);
    expect(tester.getCenter(find.text('Completed')).dy, tab);
    expect(
      tester.widget<MyListRow>(find.byType(MyListRow).first).isLarge,
      isTrue,
    );
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('the sheet changes its row at once, and the list on closing', (
    tester,
  ) async {
    final vm = await _pump(tester);
    await tester.tap(find.text('Frieren'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Increase: 16 episodes left'));
    await tester.pumpAndSettle();
    final row = find.byType(MyListRow).first;
    expect(tester.widget<MyListRow>(row).entry.progress, 13);
    // Nothing is told to AniList, nor to the rest of the app, meanwhile.
    expect(vm.findEntry(501)!.progress, 12);
    await tester.tap(find.text('Planning').last);
    await tester.pumpAndSettle();
    expect(tester.widget<MyListRow>(row).entry.status, MediaListStatus.current);

    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    expect(vm.findEntry(501)!.status, MediaListStatus.planning);
    expect(vm.findEntry(501)!.progress, 13);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Frieren'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('in the grid a cover opens the sheet, but for its foot', (
    tester,
  ) async {
    final vm = await _pump(tester);
    vm.setViewMode(ListViewMode.grid);
    await tester.pumpAndSettle();
    await tester.tapAt(
      tester.getTopLeft(find.byType(MyListCell).first) + const Offset(40, 40),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TitleSheet), findsOneWidget);
  });

  testWidgets('closed with nothing changed, the sheet leaves no trace', (
    tester,
  ) async {
    final vm = await _pump(tester);
    final before = vm.findEntry(501);
    await tester.tap(find.text('Frieren'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Increase: 16 episodes left'));
    await tester.pump();
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    // Out by the darkened list.
    await tester.tapAt(const Offset(180, 30));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Close'), findsNothing);
    expect(vm.findEntry(501), same(before));
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('a title nearly done is said in the place of the line', (
    tester,
  ) async {
    final vm = await _pump(
      tester,
      entries: [
        for (var id = 1; id <= 12; id++)
          _titled(
            sampleEntry(id: id, progress: id == 12 ? 12 : 1),
            'Title $id',
            updatedAt: 20 - id,
          ),
      ],
    );
    final tabs = tester.getRect(find.text('Planning'));
    expect(find.text('1 episode to finish'), findsOneWidget);
    expect(find.textContaining('remaining'), findsNothing);

    // Only the open list has it, and a filter brings the line back.
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    expect(find.text('1 episode to finish'), findsNothing);
    await tester.tap(find.text('Watching'));
    await tester.pumpAndSettle();
    vm.setQuickFilter(ListQuickFilter.releasing);
    await tester.pumpAndSettle();
    expect(find.text('1 episode to finish'), findsNothing);
    vm.setQuickFilter(ListQuickFilter.all);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Planning')), tabs);

    // It leads to the title, at the end of the list.
    expect(_button('Title 12').hitTestable(), findsNothing);
    await tester.tap(find.text('1 episode to finish'));
    await tester.pumpAndSettle();
    expect(_button('Title 12').hitTestable(), findsOneWidget);
    await tester.tap(_button('Title 12'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(find.text('You finished'), findsOneWidget);
    await tester.pump(MyListMoment.overTime);
    await tester.pumpAndSettle();
    expect(find.text('You finished'), findsNothing);
    expect(find.text('132 episodes remaining'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('a round number fills up, in large type too', (tester) async {
    await _pump(
      tester,
      textScale: 1.6,
      entries: [_titled(sampleEntry(progress: 99, episodes: 300), 'Bleach')],
    );
    expect(find.bySemanticsLabel('100. 1 episode to go'), findsOneWidget);
    await tester.tap(_button('Bleach'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('100. You made it'), findsOneWidget);
    // Said there, it is not said again.
    expect(find.textContaining('100 episodes'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pump(ListMoves.undoTime);
  });

  testWidgets('a planned title starts and goes to the first tab', (
    tester,
  ) async {
    final vm = await _pump(tester);
    await tester.tap(find.text('Planning'));
    await tester.pumpAndSettle();
    expect(find.text('Your best pick today'), findsOneWidget);
    expect(find.text('13 episodes   •   5 hours'), findsOneWidget);
    await tester.tap(_button('Mob Psycho 100'));
    await tester.pumpAndSettle();
    expect(find.text('Started'), findsOneWidget);
    await tester.pump(ListMoves.undoTime);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Mob Psycho 100'), findsNothing);
    expect(vm.findEntry(504)!.status, MediaListStatus.current);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a dropped title says where it stopped', (tester) async {
    MediaListEntry dropped(int id, int progress, int? episodes) => _titled(
      sampleEntry(
        id: id,
        progress: progress,
        episodes: episodes,
        status: MediaListStatus.dropped,
      ),
      'Title $id',
    );
    final vm = await _pump(
      tester,
      entries: [dropped(1, 3, 16), dropped(2, 40, null), dropped(3, 0, 12)],
    );
    vm.setSelectedStatus(MediaListStatus.dropped);
    await tester.pumpAndSettle();
    expect(find.textContaining('Stopped at 3 of 16'), findsOneWidget);
    expect(find.textContaining('Stopped at'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('only the first title shows its progress before a tap', (
    tester,
  ) async {
    await _pump(
      tester,
      entries: [
        _titled(sampleEntry(id: 1), 'Frieren', updatedAt: 9),
        _titled(sampleEntry(id: 2), 'Overlord', updatedAt: 1),
      ],
    );
    // By place: what the fake saves comes back with another name.
    final buttons = find.byType(MyListStepButton);
    double shown(int row) => tester
        .widgetList<AnimatedOpacity>(
          find.descendant(
            of: buttons.at(row),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .last
        .opacity;
    expect(shown(0), 1);
    expect(shown(1), 0);
    await tester.tap(buttons.at(1));
    await tester.pump();
    expect(shown(1), 1);
    await tester.pump(MyListStepButton.lightTime);
    expect(shown(1), 0);
    expect(shown(0), 1);
    await tester.pumpAndSettle();
    await tester.pump(ListMoves.undoTime);
  });

  testWidgets('a marked title goes up once it can no longer be undone', (
    tester,
  ) async {
    final vm = await _pump(tester);
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    await tester.tap(_button('One Piece'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(_button('One Piece'));
    await tester.pump(const Duration(seconds: 1));
    expect(vm.findEntry(502)!.progress, 12);
    expect(top('One Piece'), greaterThan(top('Frieren')));

    await tester.tap(find.text('Undo'));
    await tester.pump(const Duration(seconds: 1));
    expect(vm.findEntry(502)!.progress, 11);
    expect(find.text('Undo'), findsOneWidget);

    await tester.pump(ListMoves.undoTime);
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    expect(top('One Piece'), lessThan(top('Frieren')));
    expect(
      tester.widget<MyListRow>(find.byType(MyListRow).first).entry.mediaId,
      502,
    );
    expect(tester.takeException(), isNull);
  });

  for (final layout in [ListViewMode.list, ListViewMode.grid]) {
    testWidgets('its cover travels there over the others, in ${layout.name}', (
      tester,
    ) async {
      final (:vm, repo: _, explored: _) = await pumpMyList(
        tester,
        layout: layout,
        entries: [
          for (var id = 1; id <= 9; id++)
            myListEntry(id, 'Title $id', MediaListStatus.current),
        ],
      );
      // The last of the second line, or of the rows in sight.
      final id = layout == ListViewMode.grid ? 7 : 5;
      bool isTraveling() => tester
          .state<MyListFollowState>(find.byType(MyListFollow))
          .isTraveling;
      await tester.runAsync(() => vm.incrementProgress(vm.findEntry(id)!));
      expect(isTraveling(), isFalse);
      final moves = tester.widget<MyListView>(find.byType(MyListView)).moves;
      moves.catchUp();
      await tester.pump();
      expect(isTraveling(), isTrue);
      expect(
        tester.widget<MyListRow>(find.byType(MyListRow).first).entry.mediaId,
        id,
      );
      // The others have not left their places yet.
      final first = tester.getTopLeft(find.text('Title 1')).dy;
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.getTopLeft(find.text('Title 1')).dy, greaterThan(first));
      await tester.pumpAndSettle();
      expect(isTraveling(), isFalse);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a marked title rests without its undo before it goes', (
    tester,
  ) async {
    await _pump(tester);
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    await tester.tap(_button('One Piece'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(ListMoves.undoTime);
    expect(find.text('Undo'), findsNothing);
    expect(top('One Piece'), greaterThan(top('Frieren')));
    await tester.pump(ListMoves.restTime);
    await tester.pumpAndSettle();
    expect(top('One Piece'), lessThan(top('Frieren')));
  });

  testWidgets('what was changed on another page takes its place once back', (
    tester,
  ) async {
    final vm = await _pump(tester);
    final list = tester.element(find.byType(MyListView));
    unawaited(
      Navigator.of(
        list,
      ).push<void>(MaterialPageRoute(builder: (_) => const Text('A page'))),
    );
    await tester.pumpAndSettle();
    await vm.incrementProgress(vm.findEntry(502)!);
    await tester.pumpAndSettle();
    Navigator.of(list).pop();
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('One Piece')).dy,
      lessThan(tester.getTopLeft(find.text('Frieren')).dy),
    );
  });

  group('titles left finished', () {
    List<MediaListEntry> left(int count) => [
      for (var id = 1; id <= count; id++)
        _titled(sampleEntry(id: id, progress: 13), 'Title $id'),
      _titled(sampleEntry(id: 9, progress: 2), 'Frieren'),
    ];

    testWidgets('one is completed at once and can be taken back', (
      tester,
    ) async {
      final vm = await _pump(tester, entries: left(1));
      expect(find.text('1 title already finished'), findsOneWidget);
      await tester.tap(find.text('Mark as completed'));
      await tester.pumpAndSettle();
      expect(vm.findEntry(501)!.status, MediaListStatus.completed);
      expect(find.byType(MyListFinishedRow), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(vm.findEntry(501)!.status, MediaListStatus.current);
    });

    testWidgets('several are asked about first', (tester) async {
      final vm = await _pump(tester, entries: left(3));
      await tester.tap(find.text('Mark as completed'));
      await tester.pumpAndSettle();
      expect(find.text('Already finished'), findsOneWidget);
      expect(vm.findEntry(501)!.status, MediaListStatus.current);
    });

    testWidgets('closed, it does not come back', (tester) async {
      await _pump(tester, entries: left(2), textScale: 1.6);
      expect(tester.takeException(), isNull);
      final close = find.byTooltip('Close');
      expect(tester.getSize(close).height, greaterThanOrEqualTo(44));
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.byType(MyListFinishedRow), findsNothing);
      expect(find.text('Title 1'), findsOneWidget);
    });
  });
}
