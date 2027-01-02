import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_moment_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_view.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_step_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_auth.dart';
import 'fake_media_repository.dart';

MediaListEntry myListEntry(
  int id,
  String name,
  MediaListStatus status, {
  MediaType type = MediaType.anime,
  double score = 0,
  List<String> genres = const [],
}) => MediaListEntry(
  id: id,
  mediaId: id,
  status: status,
  score: score,
  progress: status == MediaListStatus.planning ? 0 : 3,
  media: Media(
    id: id,
    type: type,
    title: MediaTitle(userPreferred: name),
    status: 'FINISHED',
    episodes: 12,
    chapters: 12,
    genres: genres,
  ),
);

typedef MyListScreen = ({
  MyListViewModel vm,
  FakeMediaRepository repo,
  List<String?> explored,
});

/// Opens the list on [entries], or on what a failed, unfinished or
/// signed-out session shows.
Future<MyListScreen> pumpMyList(
  WidgetTester tester, {
  List<MediaListEntry> entries = const [],
  bool signedIn = true,
  Exception? error,
  bool isPending = false,
  double textScale = 1,
  ListViewMode layout = ListViewMode.list,
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = AuthViewModel(
    authRepository: FakeAuthRepository(),
    enableDeepLinks: false,
  );
  addTearDown(auth.dispose);
  final repo = FakeMediaRepository()
    ..savedMedia = {for (final entry in entries) entry.mediaId: entry.media}
    ..userListBuilder = (_, type) {
      if (error != null) throw error;
      return [
        for (final entry in entries)
          if (entry.media.type == type) entry,
      ];
    };
  if (isPending) repo.pendingLists[MediaType.anime] = Completer();
  final vm = MyListViewModel(mediaRepository: repo, authViewModel: auth);
  addTearDown(vm.dispose);
  vm.setViewMode(layout);
  await tester.runAsync(() async {
    if (signedIn) await auth.signInWithToken(token: 'tok');
    final load = vm.loadLists(both: true);
    if (!isPending) await load;
  });
  final moves = ListMoves(vm);
  addTearDown(moves.dispose);
  final moments = ListMomentViewModel(vm, now: () => DateTime(2026, 1, 20));
  addTearDown(moments.dispose);
  final explored = <String?>[];
  await tester.pumpWidget(
    MaterialApp(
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
        onOpenExplore: explored.add,
      ),
    ),
  );
  if (isPending) {
    await tester.pump(const Duration(milliseconds: 400));
  } else {
    await tester.pumpAndSettle();
  }
  return (vm: vm, repo: repo, explored: explored);
}

/// The round button of the row of [name].
Finder myListButton(String name) => find.descendant(
  of: find.ancestor(of: find.text(name), matching: find.byType(MyListRow)),
  matching: find.byType(MyListStepButton),
);
