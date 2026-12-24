import 'package:anix/domain/models/forum_thread.dart';

/// One comment as a conversation shows it.
class ForumCommentRow {
  const ForumCommentRow({
    required this.comment,
    this.depth = 0,
    this.answered,
    this.openLines = const [],
    this.hasAnswers = false,
  });

  final ForumComment comment;

  /// How many steps to the right it sits; 0 for a comment of the thread.
  final int depth;

  /// Whom it answers, when its place no longer tells (see [maxDepth]).
  final String? answered;

  /// For each step up to [depth], whether that line goes on below this row to
  /// another answer.
  final List<bool> openLines;

  /// Whether a line starts at this comment.
  final bool hasAnswers;

  /// Deeper answers stay on this step, or their text would have no width left.
  static const int maxDepth = 2;

  /// [comment] and every answer to it, in reading order.
  static Iterable<ForumCommentRow> of(ForumComment comment) =>
      _rows(comment, 0, null, const []);

  static Iterable<ForumCommentRow> _rows(
    ForumComment comment,
    int depth,
    String? answered,
    List<bool> openLines,
  ) sync* {
    final under = <({ForumComment comment, String? answered})>[
      if (depth < maxDepth)
        for (final reply in comment.replies) ...[
          (comment: reply, answered: null),
          if (depth + 1 == maxDepth) ..._deeper(reply),
        ],
    ];
    yield ForumCommentRow(
      comment: comment,
      depth: depth,
      answered: answered,
      openLines: openLines,
      hasAnswers: under.isNotEmpty,
    );
    for (final (index, row) in under.indexed) {
      yield* _rows(row.comment, depth + 1, row.answered, [
        ...openLines,
        index < under.length - 1,
      ]);
    }
  }

  static Iterable<({ForumComment comment, String? answered})> _deeper(
    ForumComment comment,
  ) sync* {
    for (final reply in comment.replies) {
      yield (comment: reply, answered: comment.user.name);
      yield* _deeper(reply);
    }
  }
}
