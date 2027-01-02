import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_threads_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_anix_forum.dart';

void main() {
  test('a vote shows at once, and its answer changes nothing else', () async {
    final world = await ForumWorld.create();
    void list({required int replies}) =>
        world.server.answers['GET threads?type=suggestion&page=1'] = {
          'items': [
            threadJson(1, more: {'replies': replies}),
          ],
        };
    final viewModel = AniXThreadsViewModel(
      repository: world.repository,
      type: AniXThreadType.suggestion,
    );
    addTearDown(viewModel.dispose);
    (int, bool, int) shown() {
      final thread = viewModel.items.single;
      return (thread.votes, thread.isVoted, thread.replyCount);
    }

    list(replies: 0);
    await viewModel.load();
    world.server.answers['PUT threads/1/vote'] = 'too_fast';
    final refused = viewModel.toggleVote(viewModel.items.single);
    expect(shown(), (4, true, 0));
    list(replies: 2);
    final loading = viewModel.load();
    await expectLater(refused, throwsException);
    await loading;
    expect(shown(), (3, false, 2));

    world.server
      ..isFar = true
      ..answers['PUT threads/1/vote'] = {'votes': 9};
    list(replies: 5);
    final again = viewModel.load();
    await Future<void>.delayed(Duration.zero);
    final accepted = viewModel.toggleVote(viewModel.items.single);
    await again;
    await accepted;
    await pumpEventQueue();
    expect(shown(), (9, true, 5));
  });
}
