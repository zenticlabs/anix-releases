import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/planned_additions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';

const _media = Media(
  id: 1,
  type: MediaType.anime,
  title: MediaTitle(userPreferred: 'Monster'),
  episodes: 74,
);

void main() {
  late FakeMediaRepository repo;
  late Completer<List<MediaListEntry>> onTheWay;
  late MyListViewModel list;
  late PlannedAdditions planned;

  setUp(() async {
    final auth = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    addTearDown(auth.dispose);
    await auth.signInWithToken(token: 'tok');
    onTheWay = Completer();
    repo = FakeMediaRepository()
      ..savedMedia = {1: _media}
      ..pendingLists[MediaType.anime] = onTheWay;
    list = MyListViewModel(mediaRepository: repo, authViewModel: auth);
    addTearDown(list.dispose);
    unawaited(list.loadLists());
    planned = PlannedAdditions(list);
    addTearDown(planned.dispose);
  });

  test('a title the list turns out to have keeps its progress', () async {
    final adding = planned.add(_media);
    expect(planned.isAdded(1), isTrue, reason: 'shows at once');
    onTheWay.complete([
      const MediaListEntry(
        id: 5,
        mediaId: 1,
        status: MediaListStatus.paused,
        score: 0,
        progress: 36,
        media: _media,
      ),
    ]);
    await adding;
    expect(repo.saveCalls, 0);
    expect(list.findEntry(1)!.progress, 36);
    expect(planned.isAdded(1), isFalse, reason: 'nothing to take back');
  });

  test('one it does not have is added once the list is here', () async {
    final adding = planned.add(_media);
    await pumpEventQueue();
    expect(repo.saveCalls, 0);
    onTheWay.complete([]);
    await adding;
    expect(repo.saveCalls, 1);
    expect(list.findEntry(1)!.status, MediaListStatus.planning);
    expect(planned.isAdded(1), isTrue);
  });
}
