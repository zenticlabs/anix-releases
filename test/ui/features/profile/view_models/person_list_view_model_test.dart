import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/person_list_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/sample_entries.dart';

void main() {
  late FakeMediaRepository repo;
  late MyListViewModel mine;
  late PersonListViewModel vm;
  const title = Media(
    id: 1,
    type: MediaType.anime,
    title: MediaTitle(userPreferred: 'Frieren'),
  );

  // The fake answers every save with the title 1.
  setUp(() async {
    final auth = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await auth.signInWithToken(token: 'tok');
    addTearDown(auth.dispose);
    MediaListEntry entry(int mediaId, {MediaListStatus? status}) => sampleEntry(
      id: mediaId,
      status: status ?? MediaListStatus.current,
    ).copyWith(mediaId: mediaId);
    repo = FakeMediaRepository()
      ..userListBuilder = (name, type) => type == MediaType.manga
          ? const []
          : name == 'lunaria'
          ? [entry(1), entry(2), entry(3, status: MediaListStatus.completed)]
          : [entry(2)];
    mine = MyListViewModel(mediaRepository: repo, authViewModel: auth);
    addTearDown(mine.dispose);
    await mine.loadLists(both: true);
    vm = PersonListViewModel(
      username: 'lunaria',
      userRepository: FakeUserRepository(repo),
      mediaRepository: repo,
      authViewModel: auth,
      myList: mine,
    );
    addTearDown(vm.dispose);
    await vm.loadUserList(MediaType.anime);
  });

  test('opens on what they are watching, and counts what both have', () {
    expect(vm.filteredEntries.map((e) => e.mediaId), unorderedEquals([1, 2]));
    expect(vm.inCommon, 1);
    expect(vm.placeOf(2)!.status, MediaListStatus.current);
    expect(vm.placeOf(1), isNull);
    expect(vm.knowsMine, isTrue);
  });

  test('completed titles open by year, the other lists by last change', () {
    vm.openList(MediaListStatus.completed);
    expect(vm.isByYear, isTrue);
    vm.openList(null);
    expect(vm.isByYear, isFalse);
    expect(vm.sortOption, ListSortOption.updated);
  });

  test('a planned title shows at once and can be taken back', () async {
    final adding = vm.addToPlanning(title);
    expect(vm.placeOf(1)!.status, MediaListStatus.planning);
    expect(vm.inCommon, 2);
    expect(vm.canUndo(1), isTrue);
    await adding;
    expect(mine.findEntry(1)!.status, MediaListStatus.planning);

    final undoing = vm.undoAdd(1);
    expect(vm.placeOf(1), isNull, reason: 'gone before AniList answers');
    await undoing;
    expect(repo.deletedEntries, [99]);
    expect(vm.canUndo(1), isFalse);
    expect(vm.inCommon, 1);
  });

  test('undone before it is saved, it is taken out once it is', () async {
    final adding = vm.addToPlanning(title);
    await vm.undoAdd(1);
    await adding;
    expect(repo.deletedEntries, [99]);
    expect(vm.placeOf(1), isNull);
  });

  test('a title AniList refuses goes back to how it was', () async {
    repo.failNextSave = true;
    await expectLater(vm.addToPlanning(title), throwsA(anything));
    expect(vm.placeOf(1), isNull);
    expect(vm.canUndo(1), isFalse);
  });

  test('filters and searches the list on screen', () async {
    repo.userListBuilder = (_, type) => const [
      MediaListEntry(
        id: 1,
        mediaId: 101,
        status: MediaListStatus.repeating,
        score: 9,
        progress: 5,
        media: Media(
          id: 101,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'Mob Psycho 100'),
          format: 'TV',
          status: 'FINISHED',
        ),
      ),
      MediaListEntry(
        id: 2,
        mediaId: 102,
        status: MediaListStatus.completed,
        score: 8,
        progress: 1,
        media: Media(
          id: 102,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'Your Name'),
          format: 'MOVIE',
          status: 'FINISHED',
        ),
      ),
    ];
    await vm.loadUserList(MediaType.anime, force: true);
    expect(vm.countForStatus(MediaListStatus.current), 1);
    expect(vm.filteredEntries.map((e) => e.mediaId), [101]);

    vm.openList(null);
    vm.applyFilters(
      quickFilter: ListQuickFilter.finished,
      formatFilter: 'MOVIE',
    );
    expect(vm.filteredEntries.map((e) => e.mediaId), [102]);

    vm.clearFilters();
    vm.setFilterQuery('mob');
    expect(vm.filteredEntries.map((e) => e.mediaId), [101]);
  });
}
