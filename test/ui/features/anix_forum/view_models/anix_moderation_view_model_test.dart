import 'package:anix/domain/models/anix_queue_item.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_moderation_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_anix_forum.dart';

void main() {
  late ForumWorld world;
  late AniXModerationViewModel vm;

  setUp(() async {
    world = await ForumWorld.create();
    world.storage.teamKey = 'team';
    world.server.answers['GET queue'] = {
      'items': [
        queueJson('thread', 1),
        queueJson('post', 2),
        queueJson('reported_post', 3),
        queueJson('message', 4, more: {'type': 'question'}),
        {'kind': 'new_kind', 'id': 9},
      ],
    };
    vm = AniXModerationViewModel(repository: world.repository);
    addTearDown(vm.dispose);
    await vm.load();
    world.server.calls.clear();
  });

  List<String> keys() => [for (final item in vm.items!) item.key];

  test('reads each kind, and leaves out what it does not know', () {
    expect(keys(), ['thread-1', 'post-2', 'reportedPost-3', 'message-4']);
    final [_, post, reported, message] = vm.items!;
    expect((post.threadId, post.postId, post.title), (50, 2, 'Thread 50'));
    expect(reported.reasons, [AniXReportReason.spam, AniXReportReason.abuse]);
    expect((message.type, message.isPrivate), (AniXThreadType.question, true));
  });

  test('decides one after the other', () async {
    await vm.answer(vm.current!, 'Good idea', progress: AniXProgress.planned);
    await vm.refuse(vm.current!, AniXRefusal.offTopic, note: 'Only the app');
    await vm.keep(vm.current!);
    await vm.markHandled(vm.current!);
    expect(vm.items, isEmpty);
    expect(world.server.calls.map((call) => [call.path, call.body]), [
      [
        'threads/1/posts',
        {
          'text': 'Good idea',
          'progress': 'planned',
          'publish': true,
          'main': true,
        },
      ],
      [
        'posts/2',
        {
          'publication': 'refused',
          'refusal': 'off_topic',
          'note': 'Only the app',
        },
      ],
      ['reports/90/keep', <String, dynamic>{}],
      [
        'threads/4',
        {'done': true},
      ],
    ]);
    expect(world.server.calls.map((call) => call.key).toSet(), {'Bearer team'});
  });

  test('what failed stays, with what was written', () async {
    world.server.answers['POST threads/1/posts'] = 'too_fast';
    final item = vm.current!;
    vm.keepDraft(item, 'Good idea');
    await expectLater(vm.answer(item, 'Good idea'), throwsException);
    expect((vm.current?.key, vm.isActing), (item.key, false));
    expect(vm.draftFor(item), 'Good idea');
  });

  test('one that is already gone leaves the queue', () async {
    world.server.answers['PATCH threads/1'] = 'not_found';
    world.server.answers['GET queue'] = {
      'items': [queueJson('post', 2)],
    };
    await expectLater(vm.approve(vm.current!), throwsException);
    await pumpEventQueue();
    expect(keys(), ['post-2']);
    // What is decided next still counts as decided here.
    world.server.calls.clear();
    await vm.approve(vm.current!);
    await pumpEventQueue();
    expect(world.server.asked, ['PATCH posts/2']);
  });

  test('keeps the order on screen when it loads again', () async {
    vm.putOff();
    expect(keys().last, 'thread-1');
    vm.pick(vm.items![1]);
    expect(keys(), ['reportedPost-3', 'post-2', 'message-4', 'thread-1']);
    await vm.load();
    expect(keys(), ['reportedPost-3', 'post-2', 'message-4', 'thread-1']);
  });

  test('a list asked for before a decision does not bring it back', () async {
    final loading = vm.load();
    await vm.approve(vm.current!);
    await loading;
    expect(keys(), isNot(contains('thread-1')));
    expect(vm.isLoading, isFalse);
  });

  test(
    'a ban takes the rest of that person along; undoing it asks again',
    () async {
      world.server.answers['POST posts/2/ban'] = {'person': 12};
      vm.pick(vm.items![1]);
      world.server.answers['GET queue'] = {
        'items': [queueJson('message', 4)],
      };
      expect(await vm.ban(vm.current!), 12);
      await pumpEventQueue();
      expect(keys(), ['message-4']);
      world.server.calls.clear();
      await vm.unban(12);
      await pumpEventQueue();
      expect(world.server.asked, ['DELETE bans/12', 'GET queue']);
    },
  );

  test('knows the kinds the server sends', () {
    expect(AniXQueueKind.values.map((kind) => kind.serverName), [
      'thread',
      'post',
      'message',
      'reported_thread',
      'reported_post',
    ]);
  });
}
