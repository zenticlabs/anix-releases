import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/utils/forum_comment_rows.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_forum_repository.dart';

void main() {
  test('lines reach the last answer, deeper ones share the last step', () {
    final rows = ForumCommentRow.of(
      sampleComment(
        1,
        replies: [
          sampleComment(
            2,
            replies: [
              sampleComment(3, replies: [sampleComment(4)]),
            ],
          ),
          sampleComment(5),
        ],
      ),
    );
    expect(
      [
        for (final row in rows)
          (
            row.comment.id,
            row.depth,
            row.answered,
            row.openLines.join(' '),
            row.hasAnswers,
          ),
      ],
      [
        (1, 0, null, '', true),
        (2, 1, null, 'true', true),
        (3, 2, null, 'true true', false),
        (4, 2, 'reader3', 'true false', false),
        (5, 1, null, 'false', false),
      ],
    );
  });

  group('a long conversation', () {
    ForumComment talk(int answers) => sampleComment(
      1,
      replies: [
        sampleComment(2, replies: [sampleComment(3)]),
        for (var id = 4; id < answers + 2; id++) sampleComment(id),
      ],
    );
    List<Object> drawn(ForumConversation conversation) => [
      for (final row in conversation.rows)
        (row.comment.id, row.openLines.join(' '), row.hasAnswers),
    ];

    test('shows two answers, with a line down to what is left', () {
      final folded = ForumConversation.of(talk(5), isOpen: false);
      expect(drawn(folded), [
        (1, '', true),
        (2, 'true', true),
        (3, 'true false', false),
      ]);
      expect(folded.hidden.map((comment) => comment.id), [4, 5, 6]);
      expect(folded.isFoldable, isTrue);
    });

    test('opens whole, and can be folded again', () {
      final open = ForumConversation.of(talk(5), isOpen: true);
      expect(open.rows, hasLength(6));
      expect(open.rows.last.openLines, [true]);
      expect(open.hidden, isEmpty);
      expect(open.isFoldable, isTrue);
    });

    test('with three answers is short', () {
      final short = ForumConversation.of(talk(3), isOpen: false);
      expect(short.rows, hasLength(4));
      expect(short.rows.last.openLines, [false]);
      expect(short.hidden, isEmpty);
      expect(short.isFoldable, isFalse);
    });

    test('knows what is in it', () {
      expect(talk(5).holds(3), isTrue);
      expect(talk(5).holds(9), isFalse);
    });
  });
}
