import 'package:anix/data/repositories/list_preferences_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/my_list_samples.dart';
import '../../../../helpers/sample_entries.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const date = FuzzyDate(year: 2020, month: 5, day: 2);

  List<int> idsOf(Iterable<MediaListEntry> entries) => [
    for (final entry in entries) entry.id,
  ];

  test('offers only titles being watched with every episode marked', () async {
    final (:vm, repo: _) = await myListOf([
      sampleEntry(id: 1, progress: 13),
      sampleEntry(id: 2),
      sampleEntry(id: 3, progress: 13, status: MediaListStatus.paused),
      sampleEntry(id: 4, progress: 13, status: MediaListStatus.repeating),
      sampleEntry(id: 5, progress: 13, episodes: null),
    ]);
    addTearDown(vm.dispose);
    expect(idsOf(vm.finishedToOffer), [1]);

    vm.setFilterQuery('frieren');
    expect(vm.finishedToOffer, isEmpty, reason: 'searching');
    vm.setFilterQuery('');
    vm.setSelectedStatus(null);
    expect(vm.finishedToOffer, isEmpty, reason: 'another list');
  });

  test('completes in one request and leaves an unknown date empty', () async {
    final (:vm, :repo) = await myListOf([
      sampleEntry(id: 1, progress: 13),
      sampleEntry(id: 2, progress: 13),
    ]);
    addTearDown(vm.dispose);

    final before = await vm.completeTitles(vm.finishedToOffer);
    expect(repo.moves.single, (
      ids: repo.moves.single.ids,
      status: MediaListStatus.completed,
      completedAt: FuzzyDate.empty,
    ));
    expect(repo.moves.single.ids, [1, 2]);
    expect(vm.finishedToOffer, isEmpty);
    expect(vm.countForStatus(MediaListStatus.completed), 2);

    await vm.undoCompletion(before);
    expect(repo.moves.last.status, MediaListStatus.current);
    expect(repo.moves.last.completedAt, FuzzyDate.empty);
    expect(idsOf(vm.finishedToOffer), [1, 2]);
  });

  test('a finish date already there is kept', () async {
    final (:vm, :repo) = await myListOf([
      sampleEntry(id: 1, progress: 13),
      sampleEntry(id: 2, progress: 13).copyWith(completedAt: date),
    ]);
    addTearDown(vm.dispose);

    await vm.completeTitles(vm.finishedToOffer);
    expect(
      [for (final move in repo.moves) (move.ids.single, move.completedAt)],
      [(1, FuzzyDate.empty), (2, null)],
    );
    expect(vm.findEntry(502)?.completedAt, date);
  });

  test('many go in batches; a refused one keeps those before it', () async {
    const count = MediaRepository.moveBatch + 5;
    final (:vm, :repo) = await myListOf([
      for (var id = 1; id <= count; id++) sampleEntry(id: id, progress: 13),
    ]);
    addTearDown(vm.dispose);
    repo.failingMove = 2;

    await expectLater(
      vm.completeTitles(vm.finishedToOffer),
      throwsA(isA<AniListException>()),
    );
    expect(vm.isCompleting, isFalse);
    expect(vm.finishedToOffer, hasLength(5));

    await vm.completeTitles(vm.finishedToOffer);
    expect(vm.finishedToOffer, isEmpty);
  });

  test('those left in Watching are not offered again, ever', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = ListPreferencesRepository(
      storage: AuthStorageService(),
    );
    final entries = [
      sampleEntry(id: 1, progress: 13),
      sampleEntry(id: 2, progress: 13),
    ];
    final first = await myListOf(entries, preferences: preferences);
    addTearDown(first.vm.dispose);
    first.vm.keepWatching([entries.first]);
    expect(idsOf(first.vm.finishedToOffer), [2]);
    await pumpEventQueue();

    final next = await myListOf(entries, preferences: preferences);
    addTearDown(next.vm.dispose);
    expect(idsOf(next.vm.finishedToOffer), [2]);
  });

  test('manga counts chapters', () async {
    final (:vm, repo: _) = await myListOf([
      sampleEntry(
        id: 1,
        type: MediaType.manga,
        episodes: null,
        chapters: 40,
        progress: 40,
      ),
    ]);
    addTearDown(vm.dispose);
    expect(idsOf(vm.finishedIn(MediaType.manga)), [1]);
  });
}
