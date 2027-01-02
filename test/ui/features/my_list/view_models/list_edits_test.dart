import 'dart:async';

import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/entry_edit.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/my_list_samples.dart';
import '../../../../helpers/sample_entries.dart';

class _Repository extends FakeMediaRepository {
  Completer<void>? saving;

  @override
  Future<void> deleteEntry({required int entryId}) async {}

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
    await saving?.future;
    return _entry(entryId ?? mediaId - _entry(0).mediaId, progress: progress);
  }
}

MediaListEntry _entry(int id, {int progress = 4}) =>
    sampleEntry(id: id, progress: progress);

/// What the viewer does to the list while AniList is still answering.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Repository repo;
  late MyListViewModel vm;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = _Repository()
      ..userListBuilder = (_, type) => type == MediaType.anime
          ? [_entry(1), _entry(2), _entry(3)]
          : const [];
    final auth = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await auth.signInWithToken(token: 'tok');
    vm = MyListViewModel(mediaRepository: repo, authViewModel: auth);
    addTearDown(() {
      vm.dispose();
      auth.dispose();
    });
    await vm.loadLists();
  });

  List<int> ids() => [
    for (final entry in vm.entriesFor(MediaType.anime)) entry.id,
  ];

  /// Refreshes the list, with [during] done before AniList answers.
  Future<void> refresh(
    Future<void> Function() during,
    List<MediaListEntry> answer,
  ) async {
    final pending = repo.pendingLists[MediaType.anime] = Completer();
    final load = vm.loadLists(forceRefresh: true);
    await during();
    pending.complete(answer);
    await load;
  }

  test('a title added while the list loads stays, once', () async {
    Future<void> add() => vm.saveEntry(
      mediaId: _entry(9).mediaId,
      status: MediaListStatus.current,
      progress: 1,
    );
    await refresh(add, [_entry(1), _entry(2), _entry(3)]);
    expect(ids(), hasLength(4));
    expect(vm.findEntry(_entry(9).mediaId), isNotNull);

    await refresh(add, [_entry(1), _entry(2), _entry(3), _entry(9)]);
    expect(ids(), hasLength(4));
  });

  test('a title removed goes alone, and does not come back', () async {
    await vm.deleteEntry(_entry(2));
    expect(ids(), [1, 3]);
    await refresh(() => vm.deleteEntry(_entry(1)), [_entry(1), _entry(3)]);
    expect(ids(), [3]);
  });

  test('one removed on the site is gone after a refresh', () async {
    await refresh(() async {}, [_entry(1), _entry(3)]);
    expect(ids(), [1, 3]);
  });

  test('undoing shows at once, before AniList answers', () async {
    final before = vm.entriesFor(MediaType.anime).first;
    final tap = vm.incrementProgress(before);
    await tap;
    expect(vm.findEntry(before.mediaId)!.progress, 5);
    repo.saving = Completer();
    final undo = vm.takeBack(before.mediaId, [tap]);
    await pumpEventQueue();
    expect(vm.findEntry(before.mediaId)!.progress, 4);
    repo.saving!.complete();
    await undo;
    expect(vm.findEntry(before.mediaId)!.progress, 4);
  });

  test('a refresh that misses what is being saved does not hide it', () async {
    final before = vm.entriesFor(MediaType.anime).first;
    repo.saving = Completer();
    final tap = vm.incrementProgress(before);
    await pumpEventQueue();
    await vm.loadLists(forceRefresh: true);
    expect(vm.findEntry(before.mediaId)!.progress, 5);
    repo.saving!.complete();
    await tap;
    await vm.loadLists(forceRefresh: true);
    expect(vm.findEntry(before.mediaId)!.progress, 4, reason: 'the last word');
  });

  test('a saved edit still says when the next episode airs', () async {
    final airing = _entry(1).copyWith(
      media: Media.fromJson({
        'id': _entry(1).mediaId,
        'type': 'ANIME',
        'status': 'RELEASING',
        'nextAiringEpisode': {
          'episode': 9,
          'airingAt':
              DateTime.now()
                  .add(const Duration(days: 3))
                  .millisecondsSinceEpoch ~/
              1000,
        },
      }),
    );
    repo.userListBuilder = (_, type) =>
        type == MediaType.anime ? [airing] : const [];
    await vm.loadLists(forceRefresh: true);
    await vm.incrementProgress(airing);
    final saved = vm.findEntry(airing.mediaId)!;
    expect(saved.progress, 5);
    expect(saved.media.nextAiringEpisode?.episode, 9);
  });

  group('a list picked for a title', () {
    MediaListEntry entry() => vm.findEntry(_entry(1).mediaId)!;

    test('shows at once, all of it seen once completed', () async {
      repo.saving = Completer();
      final moving = vm.changeStatus(entry(), MediaListStatus.completed);
      await pumpEventQueue();
      expect(entry().status, MediaListStatus.completed);
      expect(entry().progress, 13);
      repo.saving!.complete();
      await moving;
    });

    test('starts over when it is seen again', () async {
      repo.saving = Completer();
      final done = _entry(
        1,
        progress: 13,
      ).copyWith(status: MediaListStatus.completed);
      repo.userListBuilder = (_, type) =>
          type == MediaType.anime ? [done] : const [];
      await vm.loadLists(forceRefresh: true);
      final moving = vm.changeStatus(entry(), MediaListStatus.repeating);
      await pumpEventQueue();
      expect(entry().status, MediaListStatus.repeating);
      expect(entry().progress, 0);
      repo.saving!.complete();
      await moving;
    });

    test('waits for the edit being saved instead of being lost', () async {
      repo.saving = Completer();
      final stepping = vm.incrementProgress(entry());
      await pumpEventQueue();
      final rating = vm.changeScore(entry(), 3);
      repo.saving!.complete();
      await stepping;
      expect((await rating)!.after.progress, 5);
    });
  });

  group('taking back what was tapped', () {
    final old = _entry(1, progress: 12).copyWith(score: 5, notes: 'old');

    Future<({MyListViewModel vm, OneTitleRepository repo})> listOf(
      MediaListEntry entry,
    ) async {
      final (:vm, :repo, :fresh) = await savedListOf(entry);
      fresh.complete([entry]);
      await pumpEventQueue();
      return (vm: vm, repo: repo);
    }

    test('undoes the end of a title, with the date AniList gave it', () async {
      final (:vm, :repo) = await listOf(old);
      final tap = vm.incrementProgress(old);
      await tap;
      expect(repo.onSite.status, MediaListStatus.completed);
      expect(repo.onSite.completedAt, OneTitleRepository.today);
      await vm.takeBack(old.mediaId, [tap]);
      expect(EntryEdit(before: old, after: repo.onSite).isEmpty, isTrue);
      expect(vm.findEntry(old.mediaId)!.progress, 12);
    });

    test('leaves what the whole form or the site changed since', () async {
      final (:vm, :repo) = await listOf(old);
      // The score was changed on the site, after the list came.
      repo.onSite = old.copyWith(score: 9);
      final tap = vm.incrementProgress(old);
      await tap;
      await vm.saveEntry(
        entryId: old.id,
        mediaId: old.mediaId,
        status: MediaListStatus.completed,
        progress: 13,
        notes: 'mine',
      );
      await vm.takeBack(old.mediaId, [tap]);
      expect(repo.onSite.status, MediaListStatus.current);
      expect(repo.onSite.progress, 12);
      expect((repo.onSite.score, repo.onSite.notes), (9, 'mine'));
    });

    test('does nothing once the title is no longer as tapped', () async {
      final (:vm, :repo) = await listOf(old);
      final tap = vm.incrementProgress(old);
      await tap;
      await vm.saveEntry(
        entryId: old.id,
        mediaId: old.mediaId,
        status: MediaListStatus.repeating,
        progress: 3,
      );
      await vm.takeBack(old.mediaId, [tap]);
      expect(repo.onSite.status, MediaListStatus.repeating);
      expect(repo.onSite.progress, 3);
      expect(repo.saveCalls, 2);
    });

    test('tells the rewatches, which AniList counts by itself', () async {
      final seen = old.copyWith(
        status: MediaListStatus.completed,
        progress: 13,
        repeat: 2,
      );
      final (:vm, :repo) = await listOf(seen);
      final tap = vm.changeStatus(seen, MediaListStatus.repeating);
      await tap;
      await vm.takeBack(old.mediaId, [tap]);
      expect(EntryEdit(before: seen, after: repo.onSite).isEmpty, isTrue);
    });

    test('takes several in one request, without the refused ones', () async {
      final (:vm, :repo) = await listOf(old.copyWith(progress: 4));
      MediaListEntry now() => vm.findEntry(old.mediaId)!;
      final taps = [vm.incrementProgress(now())];
      await taps.last;
      taps.add(vm.changeScore(now(), 8));
      await taps.last;
      repo.failNextSave = true;
      taps.add(vm.incrementProgress(now()));
      await expectLater(taps.last, throwsA(isA<AniListException>()));
      await vm.takeBack(old.mediaId, taps);
      expect((repo.onSite.progress, repo.onSite.score), (4, 5));
      expect(repo.saveCalls, 4);
    });
  });
}
