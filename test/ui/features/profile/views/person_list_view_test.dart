import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/person_list_view_model.dart';
import 'package:anix/ui/features/profile/views/person_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/sample_entries.dart';

MediaListEntry _entry(
  int id,
  String name, {
  MediaListStatus status = MediaListStatus.current,
  double score = 0,
  int progress = 4,
  int? finished,
}) => sampleEntry(id: id, status: status, progress: progress).copyWith(
  mediaId: id,
  score: score,
  completedAt: FuzzyDate(year: finished, month: 1, day: 2),
  media: Media(
    id: id,
    type: MediaType.anime,
    title: MediaTitle(userPreferred: name),
    episodes: 12,
    duration: 24,
    status: 'FINISHED',
  ),
);

void main() {
  late FakeMediaRepository repo;
  late int profiles;

  Future<void> pump(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    profiles = 0;
    repo = FakeMediaRepository()
      ..personScoreFormat = 'POINT_100'
      ..userListBuilder = (name, type) => type == MediaType.manga
          ? const []
          : name == 'lunaria'
          ? [
              _entry(1, 'Frieren', score: 85),
              _entry(2, 'One Piece'),
              _entry(3, 'Overlord', status: MediaListStatus.dropped),
              _entry(
                4,
                'Cowboy Bebop',
                status: MediaListStatus.completed,
                finished: 2025,
              ),
              _entry(
                5,
                'Trigun',
                status: MediaListStatus.completed,
                finished: 2024,
              ),
            ]
          : [_entry(2, 'One Piece', score: 9)];
    final auth = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    addTearDown(auth.dispose);
    final mine = MyListViewModel(mediaRepository: repo, authViewModel: auth);
    addTearDown(mine.dispose);
    await tester.runAsync(() async {
      await auth.signInWithToken(token: 'tok');
      await mine.loadLists(both: true);
    });
    final vm = PersonListViewModel(
      username: 'lunaria',
      userRepository: FakeUserRepository(repo),
      mediaRepository: repo,
      authViewModel: auth,
      myList: mine,
    );
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: PersonListView(
          viewModel: vm,
          avatarUrl: null,
          onOpenProfile: () => profiles++,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder add() => find.bySemanticsLabel('Add Frieren to Planning');

  testWidgets('says what both have, and scores on the viewer’s scale', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('1 in common with lunaria'), findsOneWidget);
    expect(find.text('8.5'), findsOneWidget);
    expect(find.text('On your list: Watching  •  9'), findsOneWidget);
    expect(add(), findsOneWidget);
    expect(find.bySemanticsLabel('Add One Piece to Planning'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Profile: lunaria'));
    expect(profiles, 1);
  });

  testWidgets('plans a title and takes it back', (tester) async {
    await pump(tester);
    await tester.tap(add());
    await tester.pump();
    expect(add(), findsNothing);
    expect(find.text('On your list: Planning'), findsOneWidget);
    expect(find.text('2 in common with lunaria'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tapAt(
      tester.getRect(find.text('Undo')).bottomCenter + const Offset(0, 8),
    );
    await tester.pumpAndSettle();
    expect(repo.deletedEntries, [99]);
    expect(add(), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('"Undo" leaves by itself, the title stays', (tester) async {
    await pump(tester);
    await tester.tap(add());
    await tester.pump();
    await tester.pump(ListMoves.undoTime);
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    expect(find.text('On your list: Planning'), findsOneWidget);
  });

  testWidgets('completed by year, dropped where they stopped', (tester) async {
    await pump(tester);
    await tester.ensureVisible(find.text('Completed'));
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('2025')).dy,
      lessThan(tester.getTopLeft(find.text('2024')).dy),
    );
    await tester.ensureVisible(find.text('Dropped'));
    await tester.tap(find.text('Dropped'));
    await tester.pumpAndSettle();
    expect(find.text('Stopped at 4 of 12'), findsOneWidget);
  });

  testWidgets('back closes the search first; large type fits', (tester) async {
    await pump(tester, textScale: 1.6);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Search anime...'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'fri');
    await tester.pumpAndSettle();
    expect(find.text('One Piece'), findsNothing);
    expect(find.text('1 title'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.text('One Piece'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
