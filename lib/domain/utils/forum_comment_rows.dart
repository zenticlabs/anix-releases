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

  /// This one with a row one step in at the end of the conversation: that
  /// line reaches it, and the others stop at the last answer shown.
  ForumCommentRow _aboveMore({required bool isLast}) => ForumCommentRow(
    comment: comment,
    depth: depth,
    answered: answered,
    openLines: [
      for (final (step, isOpen) in openLines.indexed)
        step == 0 || isOpen && !isLast,
    ],
    hasAnswers: hasAnswers && !isLast,
  );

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

/// A comment and the answers to it. A long one shows only the first answers
/// until it is opened.
class ForumConversation {
  const ForumConversation._(
    this.rows, {
    this.hidden = const [],
    this.isFoldable = false,
  });

  /// With nothing folded, however long.
  ForumConversation.whole(ForumComment comment)
    : this._(ForumCommentRow.of(comment).toList());

  factory ForumConversation.of(ForumComment comment, {required bool isOpen}) {
    final all = ForumCommentRow.of(comment).toList();
    if (all.length - 1 <= _alwaysWhole) return ForumConversation._(all);
    final shown = isOpen ? all : all.sublist(0, inSight + 1);
    return ForumConversation._(
      [
        for (final (index, row) in shown.indexed)
          row._aboveMore(isLast: index == shown.length - 1),
      ],
      hidden: [for (final row in all.skip(shown.length)) row.comment],
      isFoldable: true,
    );
  }

  /// How many answers a folded one shows.
  static const int inSight = 2;

  /// Folding fewer answers than these would save nothing.
  static const int _alwaysWhole = 3;

  final List<ForumCommentRow> rows;

  /// The answers left out, in reading order.
  final List<ForumComment> hidden;

  /// Whether a last row, one step in, opens it or folds it again.
  final bool isFoldable;
}
