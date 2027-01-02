import 'dart:async';

import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/edit_entry_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/sample_entries.dart';

class _DeletingMediaRepository extends FakeMediaRepository {
  @override
  Future<void> deleteEntry({required int entryId}) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('EditEntrySheet supports direct episode jump and saves changes', (
    WidgetTester tester,
  ) async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    final mediaRepo = FakeMediaRepository();
    final vm = MyListViewModel(
      mediaRepository: mediaRepo,
      authViewModel: authVm,
    );

    const media = Media(
      id: 1,
      type: MediaType.anime,
      format: 'TV',
      status: 'FINISHED',
      title: MediaTitle(userPreferred: 'Gintama'),
      episodes: 201,
    );
    const entry = MediaListEntry(
      id: 5,
      mediaId: 1,
      status: MediaListStatus.current,
      score: 8.5,
      progress: 36,
      media: media,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: EditEntrySheet(
            media: media,
            existingEntry: entry,
            myListViewModel: vm,
          ),
        ),
      ),
    );

    expect(find.text('36 / 201'), findsOneWidget);
    await tester.tap(find.text('36 / 201'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, '145');
    await tester.tap(find.text('Set'));
    await tester.pumpAndSettle();

    expect(find.text('145 / 201'), findsOneWidget);
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(mediaRepo.saveCalls, 1);
  });

  group('opened before the list is here', () {
    const media = Media(
      id: 1,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: 'Gintama'),
      episodes: 201,
    );
    late FakeMediaRepository repo;
    late Completer<List<MediaListEntry>> list;

    /// The form for a title not known to be on the list, told to add it.
    Future<void> pumpAdding(WidgetTester tester) async {
      list = Completer();
      repo = FakeMediaRepository()..pendingLists[MediaType.anime] = list;
      final auth = AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      );
      await auth.signInWithToken(token: 'tok');
      final vm = MyListViewModel(mediaRepository: repo, authViewModel: auth);
      unawaited(vm.loadLists(both: true));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: EditEntrySheet(media: media, myListViewModel: vm),
          ),
        ),
      );
      await tester.tap(find.text('Add to List'));
      await tester.pump();
      expect(repo.saveCalls, 0);
    }

    testWidgets('a title that is on it shows what it has, kept', (
      tester,
    ) async {
      await pumpAdding(tester);
      list.complete([
        const MediaListEntry(
          id: 5,
          mediaId: 1,
          status: MediaListStatus.paused,
          score: 8.5,
          progress: 36,
          notes: 'So far so good',
          media: media,
        ),
      ]);
      await tester.pumpAndSettle();
      expect(repo.saveCalls, 0);
      expect(find.text('36 / 201'), findsOneWidget);
      expect(find.textContaining('has changed on your list'), findsOneWidget);
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('So far so good'), findsOneWidget);
      expect(find.byIcon(AppIcons.delete), findsOneWidget);

      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();
      expect(repo.saveCalls, 1);
      expect(repo.lastScore, 8.5);
    });

    testWidgets('a list that fails adds nothing and says so', (tester) async {
      await pumpAdding(tester);
      list.completeError(const AniListException(AniListErrorCode.offline));
      await tester.pumpAndSettle();
      expect(repo.saveCalls, 0);
      expect(find.textContaining('No internet connection'), findsOneWidget);
      expect(find.text('Add to List'), findsOneWidget);
    });
  });

  testWidgets(
    'EditEntrySheet shows save errors inside sheet and validates number dialog',
    (tester) async {
      final mediaRepo = RaceFakeMediaRepository()..throwSave = true;
      final graphql = AniListGraphqlService();
      final authRepo = CountingAuthRepository(
        graphqlService: graphql,
        storageService: AuthStorageService(),
      );
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.initialize();
      final listVm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );

      const media = Media(
        id: 1,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Frieren'),
        episodes: 28,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EditEntrySheet(
              media: media,
              myListViewModel: listVm,
              scoreFormat: 'POINT_5',
            ),
          ),
        ),
      );

      await tester.tap(find.text('Add to List'));
      await tester.pumpAndSettle();

      expect(find.text("Couldn't save the entry to AniList."), findsOneWidget);

      // Open number input dialog by tapping progress pill ("0 / 28").
      await tester.tap(find.text('0 / 28'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).last, '99');
      await tester.tap(find.text('Set'));
      await tester.pumpAndSettle();
      expect(find.text('Maximum allowed: 28.'), findsOneWidget);

      listVm.dispose();
      authVm.dispose();
      graphql.close();
    },
  );

  testWidgets(
    'EditEntrySheet Remover button sets onError foregroundColor under editorialMono',
    (tester) async {
      final mediaRepo = RaceFakeMediaRepository();
      final graphql = AniListGraphqlService();
      final authRepo = CountingAuthRepository(
        graphqlService: graphql,
        storageService: AuthStorageService(),
      );
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.initialize();
      final myListVm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );

      const manga = Media(
        id: 99,
        type: MediaType.manga,
        title: MediaTitle(userPreferred: 'Vagabond'),
        chapters: 327,
        volumes: 37,
      );
      const entry = MediaListEntry(
        id: 1,
        mediaId: 99,
        status: MediaListStatus.current,
        score: 9,
        progress: 100,
        progressVolumes: 37,
        media: manga,
      );

      final theme = AppTheme.dark;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: EditEntrySheet(
              media: manga,
              existingEntry: entry,
              myListViewModel: myListVm,
              scoreFormat: 'POINT_10',
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(AppIcons.delete));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      final removeButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Remove'),
      );
      final fg = removeButton.style?.foregroundColor?.resolve({});
      expect(fg, equals(theme.colorScheme.onError));
      expect(fg, isNot(equals(Colors.black)));

      myListVm.dispose();
      authVm.dispose();
      graphql.close();
    },
  );

  testWidgets(
    'EditEntrySheet shows details action when provided, pops and calls callback, and has zero overflow at 1.6x TextScaler',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'anilist_username': 'haruo',
        'anilist_user_id': 1,
      });

      final gql = AniListGraphqlService();
      addTearDown(gql.close);
      final mediaRepo = StaticListMediaRepository(gql, []);
      final authVm = AuthViewModel(
        authRepository: AuthRepository(
          graphqlService: gql,
          storageService: AuthStorageService(
            secureStorage: MemorySecureStorage('fake_token'),
          ),
        ),
        enableDeepLinks: false,
      );
      addTearDown(authVm.dispose);
      await authVm.initialize();

      final listVm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );
      addTearDown(listVm.dispose);

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1) Hidden when onOpenDetails is null, plus manga label check when provided.
      final mangaEntry = sampleEntry(
        id: 43,
        type: MediaType.manga,
        chapters: 50,
      );
      await tester.pumpWidget(
        wrapCardForTest(
          child: EditEntrySheet(
            media: mangaEntry.media,
            existingEntry: mangaEntry,
            myListViewModel: listVm,
          ),
        ),
      );
      expect(find.byTooltip('View manga page'), findsNothing);
      expect(find.byTooltip('View anime page'), findsNothing);

      var mangaDetailsCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(1.6),
            ),
            child: Scaffold(
              body: EditEntrySheet(
                media: mangaEntry.media,
                existingEntry: mangaEntry,
                myListViewModel: listVm,
                onOpenDetails: () => mangaDetailsCalls++,
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('View manga page'), findsOneWidget);

      // 2) Modal bottom sheet pop + callback test for anime at 1.6x TextScaler.
      final animeEntry = sampleEntry(id: 44);
      var animeDetailsCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(1.6),
            ),
            child: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => EditEntrySheet(
                        media: animeEntry.media,
                        existingEntry: animeEntry,
                        myListViewModel: listVm,
                        onOpenDetails: () => animeDetailsCalls++,
                      ),
                    );
                  },
                  child: const Text('Abrir'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('View anime page'), findsOneWidget);

      await tester.tap(find.byTooltip('View anime page'));
      await tester.pumpAndSettle();
      expect(animeDetailsCalls, 1);
      expect(find.byTooltip('View anime page'), findsNothing);
      expect(mangaDetailsCalls, 0);
    },
  );

  for (final (button, notice, pose) in [
    ('Save Changes', 'Saved: Frieren', SuriPose.saved),
    ('Remove', 'Removed from your list.', null),
  ]) {
    testWidgets('$button closes the sheet and says so on the page', (
      tester,
    ) async {
      final authVm = AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      );
      addTearDown(authVm.dispose);
      await authVm.signInWithToken(token: 'tok');
      final listVm = MyListViewModel(
        mediaRepository: _DeletingMediaRepository(),
        authViewModel: authVm,
      );
      addTearDown(listVm.dispose);
      const media = Media(
        id: 1,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Frieren'),
        episodes: 28,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showModalBottomSheet<bool>(
                  context: context,
                  isScrollControlled: true,
                  useRootNavigator: true,
                  builder: (_) => EditEntrySheet(
                    media: media,
                    existingEntry: const MediaListEntry(
                      id: 5,
                      mediaId: 1,
                      status: MediaListStatus.current,
                      score: 8,
                      progress: 3,
                      media: media,
                    ),
                    myListViewModel: listVm,
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      if (pose == null) {
        await tester.tap(find.byIcon(AppIcons.delete));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(button).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.byType(EditEntrySheet), findsNothing);
      expect(find.text(notice), findsOneWidget);
      expect(
        tester
            .widgetList<SuriIllustration>(find.byType(SuriIllustration))
            .map((suri) => suri.pose),
        [?pose],
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text(notice), findsNothing);
    });
  }

  testWidgets('completing stamps empty dates, kept under More options', (
    tester,
  ) async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    final mediaRepo = FakeMediaRepository();
    final vm = MyListViewModel(
      mediaRepository: mediaRepo,
      authViewModel: authVm,
    );
    const media = Media(
      id: 2,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: 'Frieren'),
      episodes: 2,
    );
    const entry = MediaListEntry(
      id: 9,
      mediaId: 2,
      status: MediaListStatus.current,
      score: 0,
      progress: 1,
      startedAt: FuzzyDate(year: 2024, month: 1, day: 5),
      media: media,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditEntrySheet(
            media: media,
            existingEntry: entry,
            myListViewModel: vm,
          ),
        ),
      ),
    );

    expect(find.text('Start date'), findsNothing, reason: 'collapsed');
    expect(find.text('1'), findsWidgets);
    await tester.tap(find.byTooltip('Increase').at(1));
    await tester.pump();
    await tester.tap(find.text('More options'));
    await tester.pumpAndSettle();

    expect(find.text('Jan 5, 2024'), findsOneWidget, reason: 'kept');
    expect(find.byTooltip('Clear date'), findsNWidgets(2));
  });

  group('savePose', () {
    const media = Media(
      id: 1,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: 'Gintama'),
    );
    const watching = MediaListEntry(
      id: 5,
      mediaId: 1,
      status: MediaListStatus.current,
      score: 8,
      progress: 3,
      media: media,
    );

    SuriPose pose({
      MediaListEntry? before = watching,
      MediaListStatus status = MediaListStatus.current,
      double score = 8,
      String scoreFormat = 'POINT_10',
    }) => EditEntrySheet.savePose(
      before: before,
      status: status,
      score: score,
      scoreFormat: scoreFormat,
    );

    test('cheers the first top score, in any score format', () {
      expect(pose(score: 10), SuriPose.topScore);
      expect(pose(score: 100, scoreFormat: 'POINT_100'), SuriPose.topScore);
      expect(
        pose(
          before: watching.copyWith(score: 3),
          score: 5,
          scoreFormat: 'POINT_5',
        ),
        SuriPose.topScore,
      );
      expect(
        pose(before: watching.copyWith(score: 10), score: 10),
        SuriPose.saved,
        reason: 'the score was already the top one',
      );
    });

    test('cheers finishing a title, the top score wins when both happen', () {
      expect(pose(status: MediaListStatus.completed), SuriPose.cheering);
      expect(
        pose(before: null, status: MediaListStatus.completed),
        SuriPose.cheering,
      );
      expect(
        pose(status: MediaListStatus.completed, score: 10),
        SuriPose.topScore,
      );
      expect(
        pose(
          before: watching.copyWith(status: MediaListStatus.completed),
          status: MediaListStatus.completed,
        ),
        SuriPose.saved,
      );
    });

    test('shows the check mark on ordinary saves', () {
      expect(pose(), SuriPose.saved);
      expect(pose(score: 9), SuriPose.saved);
    });
  });

  testWidgets('category scores fill the overall score with their average', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    final mediaRepo = FakeMediaRepository();
    final vm = MyListViewModel(
      mediaRepository: mediaRepo,
      authViewModel: authVm,
    );
    const media = Media(
      id: 1,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: 'Gintama'),
      episodes: 201,
    );
    const entry = MediaListEntry(
      id: 5,
      mediaId: 1,
      status: MediaListStatus.current,
      score: 5,
      progress: 36,
      media: media,
      advancedScores: {'Story': 8, 'Audio': 0},
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditEntrySheet(
              media: media,
              existingEntry: entry,
              myListViewModel: vm,
              scoringCategories: const ['Story', 'Audio'],
            ),
          ),
        ),
      ),
    );
    expect(find.text('SCORE BY CATEGORY'), findsOneWidget);
    expect(find.text('8.0'), findsOneWidget);

    // Audio from no score to 0.5 → (8 + 0.5) / 2 = 4.3 overall.
    final audio = find.ancestor(
      of: find.text('Audio'),
      matching: find.byType(Column),
    );
    await tester.tap(
      find.descendant(of: audio.first, matching: find.byIcon(AppIcons.add)),
    );
    await tester.pump();
    expect(find.text('4.3'), findsOneWidget);

    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(mediaRepo.lastScore, 4.3);
    expect(mediaRepo.lastAdvancedScores, [8.0, 0.5]);
  });

  testWidgets(
    'a scale known only after the sheet opened never cuts the score',
    (tester) async {
      addTearDown(() => ScoreScale.set('POINT_10_DECIMAL'));
      final authVm = AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');
      final mediaRepo = FakeMediaRepository();
      const media = Media(
        id: 1,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Gintama'),
      );
      final scoring = Completer<List<String>>();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: EditEntrySheet(
              media: media,
              existingEntry: const MediaListEntry(
                id: 5,
                mediaId: 1,
                status: MediaListStatus.current,
                score: 85,
                progress: 3,
                media: media,
              ),
              myListViewModel: MyListViewModel(
                mediaRepository: mediaRepo,
                authViewModel: authVm,
              ),
              scoringCategories: scoring.future,
            ),
          ),
        ),
      );
      // Saving waits for the scale.
      await tester.tap(find.text('Save Changes'));
      await tester.pump();
      expect(mediaRepo.saveCalls, 0);

      ScoreScale.set('POINT_100');
      scoring.complete(const []);
      await tester.pumpAndSettle();
      expect(mediaRepo.saveCalls, 1);
      expect(mediaRepo.lastScore, 85);
    },
  );
}
