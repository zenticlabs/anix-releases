import 'dart:async';

import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_list_edits.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../helpers/fake_auth.dart';
import '../../../../../helpers/fake_media_repository.dart';
import '../../../../../helpers/my_list_samples.dart';
import '../../../../../helpers/sample_entries.dart';

class _Page extends StatefulWidget {
  const _Page(this.viewModel);
  final MyListViewModel viewModel;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> with MediaDetailListEdits {
  @override
  MyListViewModel get myListViewModel => widget.viewModel;

  @override
  Widget build(BuildContext context) => const Scaffold();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<({_PageState page, MyListViewModel vm, FakeMediaRepository repo})>
  pump(WidgetTester tester, List<MediaListEntry> entries) async {
    final (:vm, :repo) = (await tester.runAsync(() => myListOf(entries)))!;
    await tester.pumpWidget(MaterialApp(home: _Page(vm)));
    return (
      page: tester.state<_PageState>(find.byType(_Page)),
      vm: vm,
      repo: repo,
    );
  }

  const media = Media(
    id: 1,
    type: MediaType.anime,
    title: MediaTitle(userPreferred: 'Frieren'),
    episodes: 28,
  );

  testWidgets('adding a title is undone by taking it out', (tester) async {
    final (:page, :vm, :repo) = await pump(tester, []);
    await page.setStatus(media, MediaListStatus.completed);
    await tester.pump();
    expect(vm.findEntry(1)?.progress, 28);
    expect(page.canUndo, isTrue);

    await page.undoEdit(media);
    expect(vm.findEntry(1), isNull);
    expect(repo.deletedEntries, [99]);
    await tester.pump();
    expect(page.canUndo, isFalse);
  });

  testWidgets('a title added can be taken out after a refused score', (
    tester,
  ) async {
    final (:page, :vm, :repo) = await pump(tester, []);
    await page.setStatus(media, MediaListStatus.current);
    repo.failNextSave = true;
    await page.rateEntry(vm.findEntry(1)!, 9);
    expect(page.canUndo, isTrue);
    await page.undoEdit(media);
    expect(vm.findEntry(1), isNull);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('one undo takes back all that was changed in a row', (
    tester,
  ) async {
    final entry = sampleEntry();
    final (:vm, :repo, fresh: _) = (await tester.runAsync(() async {
      final list = await savedListOf(entry);
      list.fresh.complete([entry]);
      await pumpEventQueue();
      return list;
    }))!;
    await tester.pumpWidget(MaterialApp(home: _Page(vm)));
    final page = tester.state<_PageState>(find.byType(_Page));
    await page.stepEntry(entry);
    await page.rateEntry(vm.findEntry(entry.mediaId)!, 10);
    await page.stepEntry(vm.findEntry(entry.mediaId)!);
    await tester.pump(const Duration(seconds: 1));
    expect((repo.onSite.progress, repo.onSite.score), (6, 10));

    await page.undoEdit(entry.media);
    expect((repo.onSite.progress, repo.onSite.score), (4, 8.5));
    expect(repo.saveCalls, 4, reason: 'the undo is one request');
  });

  testWidgets('a refused edit says so and leaves nothing to undo', (
    tester,
  ) async {
    final entry = sampleEntry();
    final (:page, :vm, :repo) = await pump(tester, [entry]);
    repo.failNextSave = true;
    await page.setStatus(entry.media, MediaListStatus.paused);
    await tester.pump();
    expect(vm.findEntry(entry.mediaId)!.status, MediaListStatus.current);
    expect(page.canUndo, isFalse);
    expect(find.text("Couldn't save the entry to AniList."), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('the undo goes away by itself', (tester) async {
    final entry = sampleEntry();
    final (:page, vm: _, repo: _) = await pump(tester, [entry]);
    await page.stepEntry(entry);
    await tester.pump(const Duration(seconds: 4));
    expect(page.canUndo, isFalse);
  });

  testWidgets('a score given on an old list leaves the rest as it is', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final old = sampleEntry();
      final (:vm, :repo, :fresh) = await savedListOf(old);
      await tester.pumpWidget(MaterialApp(home: _Page(vm)));
      final page = tester.state<_PageState>(find.byType(_Page));
      final rating = page.rateEntry(old, 10);
      expect(page.canUndo, isTrue);
      fresh.complete([repo.onSite = old.copyWith(progress: 12, score: 6)]);
      await rating;
      expect(vm.findEntry(old.mediaId)!.score, 10);
      expect(vm.findEntry(old.mediaId)!.progress, 12);
      await page.undoEdit(old.media);
      expect((repo.onSite.score, repo.onSite.progress), (6, 12));
      expect(repo.saveCalls, 2);
    });
  });

  group('taps on the step while one is being saved', () {
    final entry = sampleEntry();
    final id = entry.mediaId;

    /// The page with [taps] on the step, the first one still being saved.
    Future<({_PageState page, MyListViewModel vm, _HeldRepository repo})>
    pumpTapped(WidgetTester tester, {int taps = 3}) async {
      final repo = _HeldRepository()
        ..savedMedia = {id: entry.media}
        ..userListBuilder = (_, type) => [if (type == MediaType.anime) entry];
      final vm = (await tester.runAsync(() => _listOf(repo)))!;
      await tester.pumpWidget(MaterialApp(home: _Page(vm)));
      final page = tester.state<_PageState>(find.byType(_Page));
      for (var i = 0; i < taps; i++) {
        unawaited(page.stepEntry(page.entryOf(entry.media)!));
        await tester.pump();
      }
      return (page: page, vm: vm, repo: repo);
    }

    testWidgets('all count, one request at a time', (tester) async {
      final (:page, :vm, :repo) = await pumpTapped(tester);
      expect(page.entryOf(entry.media)!.progress, 7);
      expect(repo.asked, [5]);
      for (final progress in [5, 6, 7]) {
        expect(repo.asked.last, progress);
        repo.answer();
        await tester.pump();
      }
      expect(repo.asked, [5, 6, 7]);
      expect(vm.findEntry(id)!.progress, 7);
      expect(page.entryOf(entry.media)!.progress, 7);

      unawaited(page.undoEdit(entry.media));
      expect(page.entryOf(entry.media)!.progress, 4);
      await tester.pump();
      repo.answer();
      await tester.pump();
      expect(vm.findEntry(id)!.progress, 4);
    });

    testWidgets('an undo drops the ones not saved yet', (tester) async {
      final (:page, :vm, :repo) = await pumpTapped(tester);
      unawaited(page.undoEdit(entry.media));
      expect(page.entryOf(entry.media)!.progress, 4);
      repo.answer();
      await tester.pump();
      repo.answer();
      await tester.pump();
      expect(repo.asked, [5, 4]);
      expect(vm.findEntry(id)!.progress, 4);
      expect(page.canUndo, isFalse);

      // And one more after it starts from there.
      unawaited(page.stepEntry(page.entryOf(entry.media)!));
      await tester.pump();
      repo.answer();
      await tester.pump();
      expect(vm.findEntry(id)!.progress, 5);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('a refusal drops the rest and shows what is saved', (
      tester,
    ) async {
      final (:page, :vm, :repo) = await pumpTapped(tester);
      repo.answer();
      await tester.pump();
      repo.refuse();
      await tester.pump();
      expect(repo.asked, [5, 6]);
      expect(vm.findEntry(id)!.progress, 5);
      expect(page.entryOf(entry.media)!.progress, 5);
      expect(page.canUndo, isTrue, reason: 'the first one was saved');
      await tester.pump();
      expect(find.text("Couldn't save the entry to AniList."), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('what the whole form saves meanwhile is the last word', (
      tester,
    ) async {
      final (:page, :vm, :repo) = await pumpTapped(tester, taps: 4);
      unawaited(
        vm.saveEntry(
          entryId: entry.id,
          mediaId: id,
          status: MediaListStatus.paused,
          progress: 6,
        ),
      );
      while (!repo.isIdle) {
        repo.answer();
        await tester.pump();
      }
      expect(repo.asked, [5, 6]);
      expect(vm.findEntry(id)!.progress, 6);
      expect(vm.findEntry(id)!.status, MediaListStatus.paused);
      expect(page.entryOf(entry.media)!.progress, 6);
      expect(page.canUndo, isFalse, reason: 'it would put back 4');
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('an undo leaves those of one that ran out', (tester) async {
      final (:page, :vm, :repo) = await pumpTapped(tester);
      await tester.pump(const Duration(seconds: 4));
      expect(page.canUndo, isFalse);
      unawaited(page.stepEntry(page.entryOf(entry.media)!));
      while (!repo.isIdle) {
        repo.answer();
        await tester.pump();
      }
      expect(vm.findEntry(id)!.progress, 8);
      unawaited(page.undoEdit(entry.media));
      await tester.pump();
      repo.answer();
      await tester.pump();
      expect(vm.findEntry(id)!.progress, 7);
      await tester.pump(const Duration(seconds: 4));
    });

    /// Answers every save until none is left.
    Future<void> saveAll(WidgetTester tester, _HeldRepository repo) async {
      while (!repo.isIdle) {
        repo.answer();
        await tester.pump();
      }
    }

    testWidgets('once their undo ran out, a later one leaves them', (
      tester,
    ) async {
      for (final isSaved in [true, false]) {
        final (:page, :vm, :repo) = await pumpTapped(tester);
        await tester.pump(const Duration(seconds: 4));
        expect(page.canUndo, isFalse);
        if (isSaved) await saveAll(tester, repo);
        unawaited(page.rateEntry(page.entryOf(entry.media)!, 9));
        await tester.pump();
        if (isSaved) await saveAll(tester, repo);
        unawaited(page.undoEdit(entry.media));
        expect(page.entryOf(entry.media)!.progress, 7);
        await tester.pump();
        await saveAll(tester, repo);
        expect(vm.findEntry(id)!.progress, 7);
        expect(page.entryOf(entry.media)!.progress, 7);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('between undos, the last one counts', (tester) async {
      final (:page, :vm, :repo) = await pumpTapped(tester, taps: 1);
      for (var i = 0; i < 2; i++) {
        unawaited(page.undoEdit(entry.media));
        await tester.pump();
        unawaited(page.stepEntry(page.entryOf(entry.media)!));
        await tester.pump();
        // The first one is saved, and the next is on its way.
        if (i == 0) repo.answer();
        await tester.pump();
      }
      expect(page.entryOf(entry.media)!.progress, 5);
      await saveAll(tester, repo);
      expect(vm.findEntry(id)!.progress, 5);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('a list picked meanwhile is the last word', (tester) async {
      final (:page, :vm, :repo) = await pumpTapped(tester, taps: 2);
      unawaited(page.setStatus(entry.media, MediaListStatus.paused));
      for (var i = 0; i < 3; i++) {
        repo.answer();
        await tester.pump();
      }
      expect(repo.asked, [5, 6, 6]);
      expect(vm.findEntry(id)!.status, MediaListStatus.paused);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('one right after starting the title counts', (tester) async {
      final (:page, :vm, :repo) = await pumpTapped(tester, taps: 0);
      unawaited(page.setStatus(entry.media, MediaListStatus.repeating));
      await tester.pump();
      unawaited(page.stepEntry(page.entryOf(entry.media)!));
      await tester.pump();
      repo.answer();
      await tester.pump();
      repo.answer();
      await tester.pump();
      expect(vm.findEntry(id)!.progress, 5);
      expect(vm.findEntry(id)!.status, MediaListStatus.repeating);
      await tester.pump(const Duration(seconds: 4));
    });
  });

  group('a title picked before the list is here', () {
    late Completer<List<MediaListEntry>> list;

    /// The page of [media] with the status picked and the list on its way.
    Future<({_PageState page, MyListViewModel vm, FakeMediaRepository repo})>
    pumpPicked(WidgetTester tester) async {
      list = Completer();
      final repo = FakeMediaRepository()
        ..savedMedia = {1: media}
        ..pendingLists[MediaType.anime] = list;
      final vm = (await tester.runAsync(() => _listOf(repo, waits: false)))!;
      await tester.pumpWidget(MaterialApp(home: _Page(vm)));
      final page = tester.state<_PageState>(find.byType(_Page));
      unawaited(page.setStatus(media, MediaListStatus.current));
      await tester.pump();
      expect(repo.saveCalls, 0);
      return (page: page, vm: vm, repo: repo);
    }

    testWidgets('keeps the progress it turns out to have', (tester) async {
      final (:page, :vm, :repo) = await pumpPicked(tester);
      list.complete([
        const MediaListEntry(
          id: 10,
          mediaId: 1,
          status: MediaListStatus.paused,
          score: 0,
          progress: 12,
          media: media,
        ),
      ]);
      await tester.pump();
      expect(repo.saveCalls, 1);
      expect(vm.findEntry(1)!.status, MediaListStatus.current);
      expect(vm.findEntry(1)!.progress, 12);

      await page.undoEdit(media);
      expect(repo.deletedEntries, isEmpty);
      expect(vm.findEntry(1)!.status, MediaListStatus.paused);
      expect(vm.findEntry(1)!.progress, 12);
    });

    testWidgets('is added once the list comes without it', (tester) async {
      final (:page, :vm, :repo) = await pumpPicked(tester);
      list.complete(const []);
      await tester.pump();
      expect(repo.saveCalls, 1);
      expect(vm.findEntry(1)!.progress, 0);
      await page.undoEdit(media);
      expect(vm.findEntry(1), isNull);
    });

    testWidgets('is not added when the list fails, until it loads', (
      tester,
    ) async {
      final (:page, :vm, :repo) = await pumpPicked(tester);
      list.completeError(const AniListException(AniListErrorCode.offline));
      await tester.pump();
      expect(repo.saveCalls, 0);
      expect(page.canUndo, isFalse);
      await tester.pump();
      expect(find.textContaining('connection'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));

      repo.pendingLists.clear();
      await page.setStatus(media, MediaListStatus.current);
      expect(vm.hasLoadedType(MediaType.anime), isTrue);
      expect(vm.findEntry(1)!.status, MediaListStatus.current);
      await tester.pump(const Duration(seconds: 4));
    });
  });
}

/// A signed-in My List of what [repo] has, loaded unless it [waits] not.
Future<MyListViewModel> _listOf(
  FakeMediaRepository repo, {
  bool waits = true,
}) async {
  final auth = AuthViewModel(
    authRepository: FakeAuthRepository(),
    enableDeepLinks: false,
  );
  await auth.signInWithToken(token: 'tok');
  final vm = MyListViewModel(mediaRepository: repo, authViewModel: auth);
  final load = vm.loadLists(both: true);
  if (waits) await load;
  return vm;
}

/// Saves only when told to.
class _HeldRepository extends FakeMediaRepository {
  /// The progress each save asked for.
  final asked = <int>[];
  Completer<void> _held = Completer();

  bool get isIdle => asked.isEmpty || _held.isCompleted;
  void answer() => _held.complete();

  void refuse() {
    failNextSave = true;
    _held.complete();
  }

  @override
  Future<MediaListEntry> saveEntry({
    int? entryId,
    required int mediaId,
    required MediaListStatus status,
    required int progress,
    int? progressVolumes,
    double? score,
    int? repeat,
    String? notes,
    bool? isPrivate,
    List<double>? advancedScores,
    FuzzyDate? startedAt,
    FuzzyDate? completedAt,
  }) async {
    asked.add(progress);
    _held = Completer();
    await _held.future;
    return super.saveEntry(
      entryId: entryId,
      mediaId: mediaId,
      status: status,
      progress: progress,
      score: score,
    );
  }
}
