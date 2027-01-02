import 'dart:async';

import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/entry_edit.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/my_list/view_models/list_move.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/my_list_samples.dart';
import '../../../../helpers/sample_entries.dart';

void main() {
  test('taps in a row are all marked, and each undo takes one back', () async {
    final (:vm, :repo) = await myListOf([sampleEntry(id: 1)]);
    final moves = ListMoves(vm);
    addTearDown(moves.dispose);
    final entry = vm.allEntries.single;
    final first = moves.step(entry);
    await moves.step(entry);
    await moves.step(entry);
    expect(moves.shown(vm.allEntries.single).progress, 7);
    expect(moves.canUndo(entry.mediaId), isTrue);
    await first;
    expect(repo.saveCalls, 3);
    expect(vm.allEntries.single.progress, 7);

    for (final left in [6, 5]) {
      await moves.undo(entry.mediaId);
      expect(vm.allEntries.single.progress, left);
      expect(moves.canUndo(entry.mediaId), isTrue);
    }
    await moves.undo(entry.mediaId);
    expect(vm.allEntries.single.progress, 4);
    expect(moves.canUndo(entry.mediaId), isFalse);
  });

  test('an undo counts while the taps before it are being saved', () async {
    final (:vm, repo: _) = await myListOf([sampleEntry(id: 1)]);
    final moves = ListMoves(vm);
    addTearDown(moves.dispose);
    final entry = vm.allEntries.single;
    final id = entry.mediaId;
    final saving = moves.step(entry);
    await moves.step(entry);
    await moves.undo(id);
    expect(moves.shown(vm.findEntry(id)!).progress, 5);
    await saving;
    expect(vm.findEntry(id)!.progress, 5);

    // Back to the start and on again, all before AniList answers.
    final again = moves.step(entry);
    await moves.undo(id);
    await moves.undo(id);
    expect(moves.canUndo(id), isFalse);
    expect(moves.shown(vm.findEntry(id)!).progress, 4);
    await moves.step(vm.findEntry(id)!);
    expect(moves.shown(vm.findEntry(id)!).progress, 5);
    await again;
    expect(vm.findEntry(id)!.progress, 5);
    await moves.undo(id);
    expect(vm.findEntry(id)!.progress, 4);
  });

  testWidgets('the order is taken anew when nothing can be undone', (
    tester,
  ) async {
    final (:vm, repo: _) = (await tester.runAsync(
      () => myListOf([sampleEntry(id: 1), sampleEntry(id: 2)]),
    ))!;
    final moves = ListMoves(vm);
    final [first, second] = vm.allEntries;
    unawaited(moves.step(first));
    await tester.pump(const Duration(seconds: 3));
    unawaited(moves.step(second));
    await tester.pump(const Duration(seconds: 3));
    expect(moves.canUndo(first.mediaId), isFalse);
    expect(moves.rounds, 0, reason: 'the second can still be undone');
    await tester.pump(const Duration(seconds: 3));
    expect(moves.rounds, 1);

    // Taken back whole, there is nothing to move.
    unawaited(moves.step(vm.findEntry(first.mediaId)!));
    await tester.pump();
    unawaited(moves.undo(first.mediaId));
    await tester.pump(const Duration(seconds: 6));
    expect(moves.rounds, 1);
    moves.dispose();
  });

  testWidgets('a finished title comes back without its last episode only', (
    tester,
  ) async {
    final (:vm, repo: _) = (await tester.runAsync(
      () => myListOf([sampleEntry(id: 1, progress: 11)]),
    ))!;
    final moves = ListMoves(vm);
    final landed = <ListMove>[];
    moves.landings.listen(landed.add);
    final entry = vm.allEntries.single;
    unawaited(moves.step(entry));
    unawaited(moves.step(entry));
    await tester.pump();
    await tester.pump(ListMoves.crossTime);
    await tester.pump(ListMoves.crossFlight);
    unawaited(moves.takeBackLast(landed.single.entry.mediaId));
    await tester.pump(const Duration(seconds: 2));
    expect(vm.allEntries.single.progress, 12);
    expect(vm.allEntries.single.status, MediaListStatus.current);
    moves.dispose();
  });

  testWidgets('a finished title counts in its list until its X arrives', (
    tester,
  ) async {
    final (:vm, repo: _) = (await tester.runAsync(
      () => myListOf([sampleEntry(id: 1, progress: 12), sampleEntry(id: 2)]),
    ))!;
    final moves = ListMoves(vm);
    final launched = <ListMove>[], landed = <ListMove>[];
    moves.launches.listen(launched.add);
    moves.landings.listen(landed.add);
    final entry = vm.allEntries.first;
    unawaited(moves.step(entry));
    await tester.pump();
    expect(vm.countForStatus(MediaListStatus.current), 1);
    expect(moves.countFor(MediaListStatus.current), 2);
    expect(moves.countFor(MediaListStatus.completed), 0);
    expect(moves.leaving.single.progress, 13);
    expect(moves.canUndo(entry.mediaId), isFalse);

    await tester.pump(ListMoves.crossTime);
    expect(launched.single.isFinish, isTrue);
    expect(landed, isEmpty);
    await tester.pump(ListMoves.crossFlight);
    expect(landed.single.before.progress, 12);
    expect(moves.countFor(MediaListStatus.current), 1);
    expect(moves.countFor(MediaListStatus.completed), 1);
    expect(moves.leaving, isNotEmpty);
    await tester.pump(const Duration(seconds: 1));
    expect(moves.leaving, isEmpty);
    moves.dispose();
  });

  test('a last episode AniList refuses stays to be watched', () async {
    final (:vm, :repo) = await myListOf([sampleEntry(id: 1, progress: 12)]);
    final moves = ListMoves(vm);
    addTearDown(moves.dispose);
    repo.failNextSave = true;
    await expectLater(
      moves.step(vm.allEntries.single),
      throwsA(isA<AniListException>()),
    );
    expect(moves.leaving, isEmpty);
    expect(moves.canUndo(vm.allEntries.single.mediaId), isFalse);
    expect(vm.allEntries.single.status, MediaListStatus.current);
  });

  testWidgets('a started title waits for its undo, then leaves', (
    tester,
  ) async {
    final (:vm, repo: _) = (await tester.runAsync(
      () => myListOf([
        sampleEntry(id: 1, progress: 0, status: MediaListStatus.planning),
      ]),
    ))!;
    vm.setSelectedStatus(MediaListStatus.planning);
    final moves = ListMoves(vm);
    var launches = 0;
    moves.launches.listen((_) => launches++);
    final entry = vm.allEntries.single;
    unawaited(moves.start(entry));
    await tester.pump();
    expect(vm.allEntries.single.status, MediaListStatus.current);
    unawaited(moves.undo(entry.mediaId));
    await tester.pump(ListMoves.undoTime);
    expect(launches, 0);
    expect(vm.allEntries.single.status, MediaListStatus.planning);

    unawaited(moves.start(entry));
    await tester.pump(ListMoves.undoTime);
    expect(launches, 1);
    expect(moves.canUndo(entry.mediaId), isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(moves.leaving, isEmpty);
    moves.dispose();
  });

  test('another list opened ends what was on its way', () async {
    final (:vm, repo: _) = await myListOf([sampleEntry(id: 1, progress: 12)]);
    final moves = ListMoves(vm);
    addTearDown(moves.dispose);
    await moves.step(vm.allEntries.single);
    expect(moves.leaving, isNotEmpty);
    vm.setSelectedStatus(MediaListStatus.completed);
    expect(moves.leaving, isEmpty);
    expect(moves.countFor(MediaListStatus.completed), 1);
  });

  testWidgets('a title given another list flies there once the sheet is gone', (
    tester,
  ) async {
    final (:vm, :repo) = (await tester.runAsync(
      () => myListOf([sampleEntry(id: 1), sampleEntry(id: 2)]),
    ))!;
    final moves = ListMoves(vm);
    final launched = <ListMove>[];
    moves.launches.listen(launched.add);
    final before = vm.allEntries.first;
    final after = before.copyWith(status: MediaListStatus.paused, score: 9);
    moves.preview(after);
    expect(moves.shown(before).score, 9);
    // The row stays as one being watched until the title leaves.
    expect(moves.shown(before).status, MediaListStatus.current);

    unawaited(moves.edit(EntryEdit(before: before, after: after)));
    await tester.pump();
    expect(repo.saveCalls, 1);
    expect(vm.countForStatus(MediaListStatus.paused), 1);
    expect(moves.countFor(MediaListStatus.paused), 0);
    expect(moves.leaving.single.status, MediaListStatus.current);
    expect(launched, isEmpty);

    await tester.pump(ListMoves.sheetTime);
    expect(launched.single.entry.status, MediaListStatus.paused);
    await tester.pump(ListMoves.coverFlight);
    expect(moves.countFor(MediaListStatus.paused), 1);
    await tester.pump(const Duration(seconds: 1));
    expect(moves.leaving, isEmpty);
    moves.dispose();
  });

  test('a refused edit puts back only what it changed', () async {
    final (:vm, :repo) = await myListOf([sampleEntry(id: 1)]);
    final moves = ListMoves(vm);
    addTearDown(moves.dispose);
    final before = vm.allEntries.single;
    repo.failNextSave = true;
    final after = before.copyWith(status: MediaListStatus.dropped, score: 2);
    await expectLater(
      moves.edit(EntryEdit(before: before, after: after)),
      throwsA(isA<AniListException>()),
    );
    final now = vm.allEntries.single;
    expect((now.status, now.score), (MediaListStatus.current, before.score));
    expect(moves.leaving, isEmpty);
    expect(moves.shown(now).score, before.score);
  });

  test(
    'an edit sends only what changed, and nothing when nothing did',
    () async {
      final (:vm, :repo) = await myListOf([sampleEntry(id: 1)]);
      final moves = ListMoves(vm);
      addTearDown(moves.dispose);
      final before = vm.allEntries.single;
      await moves.edit(EntryEdit(before: before, after: before));
      expect(repo.saveCalls, 0);
      await moves.edit(
        EntryEdit(before: before, after: before.copyWith(progress: 6)),
      );
      expect(repo.saveCalls, 1);
      expect(repo.lastScore, isNull);
      expect(moves.leaving, isEmpty);
      expect(vm.allEntries.single.progress, 6);
    },
  );

  testWidgets('a removed title leaves its row once AniList agrees', (
    tester,
  ) async {
    final (:vm, :repo) = (await tester.runAsync(
      () => myListOf([sampleEntry(id: 1), sampleEntry(id: 2)]),
    ))!;
    final moves = ListMoves(vm);
    final entry = vm.allEntries.first;
    unawaited(moves.remove(entry));
    await tester.pump();
    expect(repo.deletedEntries, [entry.id]);
    expect(vm.allEntries.length, 1);
    expect(moves.moveOf(entry.mediaId)!.stage, ListMoveStage.closing);
    await tester.pump(ListMoves.closeTime);
    expect(moves.leaving, isEmpty);
    moves.dispose();
  });

  group('a list from an earlier launch turns out to be old', () {
    MediaListEntry frieren(
      int progress,
      MediaListStatus status, {
      double score = 0,
    }) => sampleEntry(
      id: 1,
    ).copyWith(progress: progress, status: status, score: score);

    for (final undoes in [false, true]) {
      test('the title started is as it was there, '
          '${undoes ? 'undone at once' : 'with nothing to undo'}', () async {
        final old = frieren(0, MediaListStatus.planning);
        final (:vm, :repo, :fresh) = await savedListOf(old);
        final moves = ListMoves(vm);
        addTearDown(moves.dispose);
        final starting = moves.start(vm.allEntries.single);
        final undoing = undoes ? moves.undo(old.mediaId) : null;
        fresh.complete([frieren(9, MediaListStatus.paused, score: 8)]);
        await starting;
        await undoing;
        expect(moves.moveOf(old.mediaId), isNull);
        expect(moves.canUndo(old.mediaId), isFalse);
        expect(repo.saveCalls, 0);
        expect(vm.findEntry(old.mediaId)!.progress, 9);
        expect(vm.findEntry(old.mediaId)!.status, MediaListStatus.paused);
      });
    }

    for (final starts in [false, true]) {
      test('${starts ? 'starting' : 'marking'} it can be undone before, and '
          'keeps the score and the notes of the real one', () async {
        final old = starts
            ? frieren(0, MediaListStatus.planning, score: 5)
            : frieren(3, MediaListStatus.current, score: 5);
        final (:vm, :repo, :fresh) = await savedListOf(old);
        final moves = ListMoves(vm);
        addTearDown(moves.dispose);
        final entry = vm.allEntries.single;
        final tapping = starts ? moves.start(entry) : moves.step(entry);
        final undoing = moves.undo(old.mediaId);
        final real = old.copyWith(score: 9, notes: 'mine', updatedAt: 7);
        fresh.complete([repo.onSite = real]);
        await tapping;
        await undoing;
        expect(EntryEdit(before: real, after: repo.onSite).isEmpty, isTrue);
        expect(moves.canUndo(old.mediaId), isFalse);

        final again = starts ? moves.start(real) : moves.step(real);
        await again;
        expect(moves.canUndo(old.mediaId), isTrue);
        expect(repo.onSite.notes, 'mine');
      });
    }

    test('its last episode marked does not finish it', () async {
      final last = sampleEntry(id: 1).media.totalUnits! - 1;
      final old = frieren(last, MediaListStatus.current);
      final (:vm, :repo, :fresh) = await savedListOf(old);
      final moves = ListMoves(vm);
      addTearDown(moves.dispose);
      final marking = moves.step(vm.allEntries.single);
      expect(moves.moveOf(old.mediaId)!.isFinish, isTrue);
      fresh.complete([frieren(last, MediaListStatus.paused)]);
      await marking;
      expect(moves.moveOf(old.mediaId), isNull);
      expect(moves.canUndo(old.mediaId), isFalse);
      expect(repo.saveCalls, 0);
    });
  });
}
