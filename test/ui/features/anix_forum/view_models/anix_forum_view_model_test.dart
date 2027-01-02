import 'package:anix/domain/models/anix_forum_exception.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_threads_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_anix_forum.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a draft stays until it is sent', () async {
    final world = await ForumWorld.create();
    final viewModel = world.viewModel;
    expect(await viewModel.send(), isNull, reason: 'nothing written');
    viewModel.keepDraft(
      const AniXDraft(title: 'T', text: 'X', isPrivate: true),
    );
    world.server.answers['POST threads'] = 'limit';
    await expectLater(viewModel.send(), throwsA(isA<AniXForumException>()));
    expect((viewModel.draft.title, viewModel.isSending), ('T', false));

    world.server.answers['POST threads'] = {'id': 5};
    expect(await viewModel.send(), 5);
    expect(viewModel.draft.title, isEmpty);
    expect(viewModel.sentPrivately, isTrue);
  });

  test('news are asked once an hour, and not by guests', () async {
    final world = await ForumWorld.create();
    world.server.answers['GET news?after=0'] = {
      'items': [threadJson(1)],
    };
    await world.viewModel.checkNews();
    await world.viewModel.checkNews();
    expect(world.viewModel.hasNews, isTrue);
    expect(world.server.asked, ['GET news?after=0']);

    final guest = await ForumWorld.create(signedIn: false);
    await guest.viewModel.checkNews();
    expect(guest.server.calls, isEmpty);
  });

  test('an announcement is new until the first page shows it', () async {
    final world = await ForumWorld.create();
    world.server.answers
      ..['GET news?after=0'] = {
        'announcements': [announcementJson(4)],
      }
      ..['GET home'] = {'announcement': announcementJson(4)};
    await world.viewModel.checkNews();
    expect(world.viewModel.hasNews, isTrue);
    await world.viewModel.load();
    await pumpEventQueue();
    expect(world.viewModel.hasNews, isFalse);
    expect(await world.repository.getSeenAnnouncement(), 4);
  });

  test('the forum is explained once per phone, and never to AniX', () async {
    final world = await ForumWorld.create();
    world.storage.teamKey = 'team';
    expect(await world.viewModel.wantsGuide(), isFalse);
    world.storage.teamKey = null;
    expect(await world.viewModel.wantsGuide(), isTrue);
    await world.viewModel.markGuideSeen();
    expect(await world.viewModel.wantsGuide(), isFalse);
  });

  test('the first page comes again after what the viewer does', () async {
    final world = await ForumWorld.create();
    world.server.answers['GET home'] = {
      'counts': {'suggestion': 2},
      'latest': [threadJson(1)],
      'mine': {'count': 1, 'unread': 1},
    };
    await world.viewModel.load();
    expect(world.viewModel.hasNews, isTrue);
    world.server.answers['GET home'] = 'server';
    await world.repository.markSeen(1);
    await pumpEventQueue();
    expect(world.viewModel.home!.latest, hasLength(1), reason: 'kept');
    expect(world.viewModel.error, isNotNull);
  });

  test('a list follows a vote given inside the thread', () async {
    final world = await ForumWorld.create();
    world.server.answers
      ..['GET threads?type=suggestion&page=1'] = {
        'items': [threadJson(1), threadJson(2)],
      }
      ..['PUT threads/2/vote'] = {'votes': 9};
    final list = AniXThreadsViewModel(
      repository: world.repository,
      type: AniXThreadType.suggestion,
    );
    addTearDown(list.dispose);
    await list.load();
    await world.repository.setVote(list.items[1], isVoted: true);
    await pumpEventQueue();
    expect([for (final t in list.items) t.votes], [3, 9]);
    expect(world.server.asked, hasLength(2), reason: 'not loaded again');

    world.server.answers['DELETE threads/2/vote'] = 'too_fast';
    await expectLater(list.toggleVote(list.items[1]), throwsA(anything));
    expect(list.items[1].votes, 9);
  });
}
