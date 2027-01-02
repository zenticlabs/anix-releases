import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/forum_front.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_forum_repository.dart';

Media _title(int id) => Media.fromJson({
  'id': id,
  'bannerImage': 'https://i.example/$id.png',
  'coverImage': {'large': 'https://i.example/c$id.png'},
});

void main() {
  test('the episodes are of the week, the most answered first', () {
    final front = ForumFront.of([
      listedThread(1, replies: 9000, media: _title(1)),
      releaseThread(2, replies: 5, media: _title(2)),
      releaseThread(3, replies: 80),
      releaseThread(4, replies: 40, media: _title(4)),
      releaseThread(5, media: _title(5), age: const Duration(days: 8)),
    ], now: DateTime.now());
    expect([for (final thread in front.episodes) thread.id], [4, 2]);
    // One that is not in the row right below it.
    expect(front.picture?.id, 1);
    expect(
      [for (final user in front.lastRepliers) user.name],
      ['replier1', 'replier2', 'replier3'],
    );
    expect(front.lastReplyAt, greaterThan(0));
  });

  test('nothing to show from nothing', () {
    final front = ForumFront.of(const [], now: DateTime.now());
    expect(front.episodes, isEmpty);
    expect(front.picture, isNull);
  });
}
