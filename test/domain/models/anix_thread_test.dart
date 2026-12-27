import 'package:anix/domain/models/anix_thread.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anix_forum.dart';

void main() {
  test('reads a thread, and refuses what it does not know', () {
    final thread = AniXThread.tryParse(
      wholeThreadJson(
        4,
        type: 'problem',
        more: {
          'progress': 'started',
          'publication': 'refused',
          'refusal': 'off_topic',
          'unread': true,
          'answer': postJson(9, more: {'team': true, 'name': null}),
        },
      ),
    )!;
    expect(thread.type, AniXThreadType.problem);
    expect(thread.progress, AniXProgress.started);
    expect(thread.refusal, AniXRefusal.offTopic);
    expect(thread.isOpen, isFalse);
    expect(thread.isUnread, isTrue);
    expect(thread.answer!.isTeam, isTrue);
    expect(thread.blocks.single.spans[1].bold, isTrue);

    expect(AniXThread.tryParse(threadJson(1, type: 'poll')), isNull);
    expect(AniXThread.tryParse(const {'id': 'x'}), isNull);
    expect(
      AniXThread.tryParse(threadJson(1, more: {'publication': 'other'})),
      isNull,
      reason: 'what may not be public must not look public',
    );
  });

  test('replies go under what they answer, or by themselves', () {
    final posts = [
      for (final json in [
        postJson(1),
        postJson(2, more: {'team': true, 'name': null}),
        postJson(3, parent: 1),
        postJson(4, parent: 99),
        postJson(5, parent: 3),
        // A loop the server never makes.
        postJson(6, parent: 6),
      ])
        AniXPost.tryParse(json)!,
    ];
    final rows = aniXReplyRows(posts);
    expect(
      [for (final row in rows) (row.comment.id, row.depth)],
      [(1, 0), (3, 1), (5, 2), (2, 0), (4, 0), (6, 0)],
    );
    expect(rows[3].comment.user.name, 'AniX');
  });
}
