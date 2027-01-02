import 'dart:math' as math;

import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Paints the release-years area chart behind [ProfileReleaseYearsCard].
class ReleaseYearsAreaPainter extends CustomPainter {
  ReleaseYearsAreaPainter({
    required this.years,
    required this.activeYear,
    required this.accent,
    required this.leftPad,
    required this.rightPad,
  });

  final List<ReleaseYearStat> years;
  final int activeYear;
  final Color accent;
  final double leftPad;
  final double rightPad;

  @override
  void paint(Canvas canvas, Size size) {
    if (years.isEmpty) return;

    const topPad = 12.0;
    const bottomPad = 6.0;
    final chartW = math.max(1.0, size.width - leftPad - rightPad);
    final chartH = math.max(1.0, size.height - topPad - bottomPad);

    double valueFor(ReleaseYearStat item) => item.count.toDouble();

    final rawMax = years.fold<double>(1.0, (m, y) => math.max(m, valueFor(y)));

    final gridPaint = Paint()
      ..color = AppTheme.borderSubtle.withValues(alpha: 0.55)
      ..strokeWidth = 1;

    for (final frac in const [0.0, 0.5, 1.0]) {
      final y = topPad + chartH * frac;
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );

      final tickVal = rawMax * (1 - frac);
      final label = tickVal.round().toString();
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: AppTheme.textMuted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: leftPad - 6);
      tp.paint(canvas, Offset(leftPad - tp.width - 6, y - tp.height / 2));
    }

    final firstYear = years.first.releaseYear;
    final lastYear = years.last.releaseYear;
    final yearSpan = lastYear - firstYear;

    final points = <Offset>[];
    var activeIndex = 0;
    for (var i = 0; i < years.length; i++) {
      final t = yearSpan <= 0
          ? 0.5
          : (years[i].releaseYear - firstYear) / yearSpan;
      final x = leftPad + chartW * t;
      final norm = (valueFor(years[i]) / rawMax).clamp(0.0, 1.0);
      final y = topPad + chartH * (1.0 - norm);
      points.add(Offset(x, y));
      if (years[i].releaseYear == activeYear) {
        activeIndex = i;
      }
    }

    // Active crosshair vertical line
    final activePt = points[activeIndex];
    canvas.drawLine(
      Offset(activePt.dx, topPad),
      Offset(activePt.dx, topPad + chartH),
      Paint()
        ..color = accent.withValues(alpha: 0.45)
        ..strokeWidth = 1.2,
    );

    if (points.length == 1) {
      canvas.drawCircle(
        activePt,
        8,
        Paint()..color = accent.withValues(alpha: 0.25),
      );
      canvas.drawCircle(activePt, 4, Paint()..color = accent);
      return;
    }

    // Horizontal tangents at every point keep the curve inside the chart.
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final ctrlX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(ctrlX, p0.dy, ctrlX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, topPad + chartH)
      ..lineTo(points.first.dx, topPad + chartH)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [accent.withValues(alpha: 0.28), accent.withValues(alpha: 0.0)],
      ).createShader(Rect.fromLTWH(leftPad, topPad, chartW, chartH));

    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, strokePaint);

    final dotPaint = Paint()..color = accent;
    for (var i = 0; i < years.length; i++) {
      if (i == activeIndex) {
        canvas.drawCircle(
          points[i],
          8.5,
          Paint()..color = accent.withValues(alpha: 0.26),
        );
        canvas.drawCircle(points[i], 4.5, dotPaint);
        canvas.drawCircle(
          points[i],
          2.0,
          Paint()..color = AppTheme.surfaceElevated,
        );
      } else if (years.length <= 16) {
        canvas.drawCircle(points[i], 2.2, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant ReleaseYearsAreaPainter oldDelegate) {
    return !listEquals(oldDelegate.years, years) ||
        oldDelegate.activeYear != activeYear ||
        oldDelegate.accent != accent;
  }
}
