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
}
