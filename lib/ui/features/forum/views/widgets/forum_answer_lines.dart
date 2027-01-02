import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The lines that cross a row of a conversation: those still open on its
/// left, the curve into its picture and the one that starts under it.
class ForumAnswerLines extends CustomPainter {
  const ForumAnswerLines({
    required this.depth,
    this.openLines = const [],
    this.hasAnswers = false,
  });

  /// See `ForumCommentRow`.
  final int depth;
  final List<bool> openLines;
  final bool hasAnswers;

  static const double avatarSize = 28;
  static const double headerHeight = 44;

  /// From one picture to the next step's, which sits under the text.
  static const double step = avatarSize + 10;

  static const double _radius = 10;
  static const double _gap = 5;

  @override
  void paint(Canvas canvas, Size size) {
    const picture = avatarSize / 2;
    const middle = headerHeight / 2;
    final paint = Paint()
      ..color = AppTheme.borderSubtle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    double column(int at) => picture + at * step;

    for (final (at, isOpen) in openLines.indexed) {
      if (!isOpen) continue;
      final x = column(at);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    if (depth > 0) {
      final x = column(depth - 1);
      canvas.drawPath(
        Path()
          ..moveTo(x, 0)
          ..lineTo(x, middle - _radius)
          ..quadraticBezierTo(x, middle, x + _radius, middle)
          ..lineTo(column(depth) - picture - _gap, middle),
        paint,
      );
    }
    if (hasAnswers) {
      final x = column(depth);
      canvas.drawLine(
        Offset(x, middle + picture + _gap),
        Offset(x, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(ForumAnswerLines oldDelegate) =>
      oldDelegate.depth != depth ||
      oldDelegate.hasAnswers != hasAnswers ||
      !listEquals(oldDelegate.openLines, openLines);
}
