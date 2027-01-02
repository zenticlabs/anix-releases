import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_thread_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_anix_forum.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  AniXThreadViewModel create(ForumWorld world, {AniXThread? listed}) {
    final viewModel = AniXThreadViewModel(
      repository: world.repository,
      authViewModel: world.auth,
      profileViewModel: world.profile,
      threadId: 1,
      thread: listed,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  test('marks its own as seen, and keeps the main answer apart', () async {
    final world = await ForumWorld.create();
    final answer = postJson(5, more: {'team': true, 'name': null});
    world.server.answers['GET threads/1?page=1'] = wholeThreadJson(
      1,
      posts: [postJson(4), answer],
      more: {'mine': true, 'unread': true, 'answer': answer},
    );
    final viewModel = create(world);
    await viewModel.load();
    await pumpEventQueue();
    expect(world.server.asked, contains('POST threads/1/seen'));
    expect(viewModel.replies.map((post) => post.id), [4]);
  });

  test('a vote and a like show at once and go back when refused', () async {
    final world = await ForumWorld.create();
    world.server.answers['GET threads/1?page=1'] = wholeThreadJson(
      1,
      posts: [postJson(4)],
    );
    final viewModel = create(world);
    await viewModel.load();

    world.server.answers['PUT threads/1/vote'] = 'too_fast';
    final voting = viewModel.toggleVote();
    expect((viewModel.thread!.votes, viewModel.thread!.isVoted), (4, true));
    await expectLater(voting, throwsA(anything));
    expect((viewModel.thread!.votes, viewModel.thread!.isVoted), (3, false));

    world.server.answers['PUT posts/4/like'] = {'likes': 9};
    final liking = viewModel.toggleLike(viewModel.items.single);
    expect(viewModel.items.single.likeCount, 2);
    await liking;
    expect(viewModel.items.single.likeCount, 9);
  });

  for (final (answer, votes, isVoted) in [
    (const {'votes': 8}, 8, true),
    ('too_fast', 3, false),
  ]) {
    test('the text that arrives while a vote is on its way stays, '
        '${isVoted ? 'accepted' : 'refused'}', () async {
      final world = await ForumWorld.create();
      world.server
        ..isFar = true
        ..answers['GET threads/1?page=1'] = wholeThreadJson(
          1,
          more: {'answer': postJson(5)},
        )
        ..answers['PUT threads/1/vote'] = answer;
      final viewModel = create(
        world,
        listed: AniXThread.tryParse(threadJson(1)),
      );
      final loading = viewModel.load();
      // The thread was asked for before the vote: it arrives first.
      await Future<void>.delayed(Duration.zero);
      expect(viewModel.isWhole, isFalse);
      final voting = viewModel.toggleVote().catchError((Object _) {});
      await loading;
      await voting;
      final thread = viewModel.thread!;
      expect((thread.votes, thread.isVoted), (votes, isVoted));
      expect(thread.blocks, isNotEmpty);
      expect(thread.answer?.id, 5);
    });
  }

  test('a reply forgets its draft and shows, on a later page too', () async {
    final world = await ForumWorld.create();
    world.server.answers
      ..['GET threads/1?page=1'] = wholeThreadJson(
        1,
        posts: [postJson(4)],
        hasNextPage: true,
      )
      ..['GET threads/1?page=2'] = wholeThreadJson(1, posts: [postJson(5)]);
    final viewModel = create(world);
    await viewModel.load();
    viewModel.keepDraft(4, 'half');
    await viewModel.reply('done', to: 4);
    expect(viewModel.draftFor(4), isEmpty);
    expect(viewModel.items.map((post) => post.id), [4, 5]);
    final sent = world.server.calls.singleWhere((c) => c.method == 'POST');
    expect(sent.body['parent'], 4);
    expect(sent.body['avatar'], 'https://s4.anilist.co/neko.png');
  });

  test('a private conversation comes whole', () async {
    final world = await ForumWorld.create();
    for (var page = 1; page <= 3; page++) {
      world.server.answers['GET threads/1?page=$page'] = wholeThreadJson(
        1,
        posts: [postJson(page)],
        hasNextPage: page < 3,
        more: {'private': true},
      );
    }
    final viewModel = create(world);
    await viewModel.load();
    expect(viewModel.items.map((post) => post.id), [1, 2, 3]);
  });

  test('loading again while its pages arrive ends, with all of them', () async {
    final world = await ForumWorld.create();
    for (var page = 1; page <= 3; page++) {
      world.server.answers['GET threads/1?page=$page'] = wholeThreadJson(
        1,
        posts: [postJson(page)],
        hasNextPage: page < 3,
        more: {'private': true},
      );
    }
    world.server.isFar = true;
    final viewModel = create(world);
    var isFirst = true;
    late final Future<void> again;
    viewModel.addListener(() {
      if (viewModel.items.length != 1 || !isFirst) return;
      isFirst = false;
      again = viewModel.load();
    });
    await viewModel.load();
    await again;
    expect(viewModel.items.map((post) => post.id), [1, 2, 3]);
  });
}
