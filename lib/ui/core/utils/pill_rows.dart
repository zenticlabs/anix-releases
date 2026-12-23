import 'package:flutter/widgets.dart';

/// How many of the first items, [widths] wide, a `Wrap` puts in [rows] rows.
int countInRows(
  Iterable<double> widths, {
  required double maxWidth,
  required int rows,
  required double spacing,
}) {
  var count = 0;
  var row = 1;
  var used = 0.0;
  for (final width in widths) {
    if (used > 0 && used + spacing + width > maxWidth) {
      if (++row > rows) break;
      used = 0;
    }
    used += (used > 0 ? spacing : 0) + width;
    count++;
  }
  return count;
}

/// The width a one-line `Text.rich` of [span] takes here, rounded up.
double spanWidth(BuildContext context, TextSpan span) {
  final painter = TextPainter(
    text: TextSpan(style: DefaultTextStyle.of(context).style, children: [span]),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width.ceilToDouble();
  painter.dispose();
  return width;
}
