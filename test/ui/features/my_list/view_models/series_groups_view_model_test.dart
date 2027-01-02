import 'package:anix/data/repositories/list_preferences_repository.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/series_groups_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/series_samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  var entries = apothecaryList();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    entries = apothecaryList();
  });

  late FakeMediaRepository repo;
  late MyListViewModel list;
  late SeriesGroupsViewModel groups;

  Future<void> start() async {
    final auth = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await auth.signInWithToken(token: 'tok');
    repo = FakeMediaRepository()
      ..seriesLinks = apothecaryLinks()
      ..userListBuilder = (_, type) =>
          type == MediaType.anime ? entries : const [];
    list = MyListViewModel(mediaRepository: repo, authViewModel: auth);
    groups = SeriesGroupsViewModel(
      list: list,
      mediaRepository: repo,
      authViewModel: auth,
      preferences: ListPreferencesRepository(storage: AuthStorageService()),
    );
    await list.loadLists();
  }

  List<int> shown() => [
    for (final entry in groups.collapse(list.filteredEntries)) entry.mediaId,
  ];

  test('asks for the links only once Completed opens, and once', () async {
    await start();
    expect(repo.seriesLinksCalls, 0);
    list.setSelectedStatus(MediaListStatus.completed);
    await pumpEventQueue();
    expect(repo.seriesLinksCalls, 1);
    list.setSelectedStatus(null);
    list.setSelectedStatus(MediaListStatus.completed);
    await pumpEventQueue();
    expect(repo.seriesLinksCalls, 1);
  });

  test('one title per series, placed by its mean in the score order', () async {
    await start();
    list.setSelectedStatus(MediaListStatus.completed);
    await pumpEventQueue();
    // The mean, 9, goes under Cowboy Bebop's 9.2.
    list.setSortOption(ListSortOption.score);
    expect(shown(), [9, 2]);
  });

  test('a series is in order as one title, and flipping it mirrors', () async {
    entries = [
      seriesEntry(
        seriesMedia(1, 'The Apothecary Diaries', average: 90),
        updated: 10,
      ),
      seriesEntry(
        seriesMedia(2, 'The Apothecary Diaries Season 2', average: 70),
        finishedMonth: 9,
        updated: 90,
      ),
      seriesEntry(
        seriesMedia(9, 'The Boy and the Beast', average: 85),
        finishedMonth: 5,
        updated: 50,
      ),
    ];
    await start();
    list.setSelectedStatus(MediaListStatus.completed);
    await pumpEventQueue();
    // First out of the two cards, in the order as it starts.
    list.setSortOption(ListSortOption.score);
    for (final (option, first) in [
      // Finished last in September, after May.
      (ListSortOption.completion, 1),
      (ListSortOption.updated, 1),
      // A mean of 80, under 85, although a season has 90.
      (ListSortOption.communityScore, 9),
      // By the name on the card: "The Apothecary Diaries".
      (ListSortOption.title, 1),
    ]) {
      list.setSortOption(option);
      final order = shown().map((id) => id == 9 ? 9 : 1).toList();
      expect(order, [first, first == 9 ? 1 : 9], reason: option.name);
      list.setSortOption(option);
      expect(
        shown().map((id) => id == 9 ? 9 : 1),
        order.reversed,
        reason: '${option.name} flipped',
      );
    }
  });

  test('a series is new only once, on any later run too', () async {
    await start();
    list.setSelectedStatus(MediaListStatus.completed);
    await pumpEventQueue();
    final group = groups.groupOf(2)!;
    expect(groups.markOpened(group), isTrue);
    expect(groups.markOpened(group), isFalse);
    await pumpEventQueue();
    await start();
    await pumpEventQueue();
    expect(groups.markOpened(group), isFalse);
  });

  test('other lists stay as they were', () async {
    await start();
    list.setSelectedStatus(MediaListStatus.dropped);
    await pumpEventQueue();
    expect(groups.groupOf(1) != null && shown().length < 4, isFalse);
    expect(repo.seriesLinksCalls, 0);
  });
}
