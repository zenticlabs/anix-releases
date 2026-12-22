import 'dart:math' as math;

import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A corner of [RadarChart]: both values go from 0 (center) to 1 (edge).
typedef RadarAxis = ({
  String label,

  /// Small number under the label, if any.
  String? caption,
  double first,
  double second,
});

/// Two filled shapes over the same axes, so what sticks out of each one shows
/// at a glance. Tapping a corner selects it.
class RadarChart extends StatelessWidget {
  const RadarChart({
    super.key,
    required this.axes,
    required this.firstColor,
    required this.secondColor,
    required this.selectedIndex,
    required this.onSelect,
  });

  /// [minAxes] to 6 of them.
  final List<RadarAxis> axes;
  final Color firstColor;
  final Color secondColor;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  /// With fewer corners the shapes say nothing.
  static const int minAxes = 5;

  static const double _maxRadius = 92;

  static double _labelHeight(BuildContext context) =>
      math.max(44, MediaQuery.textScalerOf(context).scale(12.5) * 2.7);

  /// The chart's height, for siblings that should match it.
  static double heightOf(BuildContext context) =>
      2 * (_maxRadius + _labelHeight(context)) + 20;

  @override
  Widget build(BuildContext context) {
    final height = heightOf(context);
    final labelHeight = _labelHeight(context);
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final radius = math.min(_maxRadius, width * 0.29);
          final center = Offset(width / 2, height / 2);
          final labelWidth = width * 0.29;
          final labelDistance = radius + labelHeight / 2 + 10;

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _RadarPainter(
                    axes: axes,
                    radius: radius,
                    firstColor: firstColor,
                    secondColor: secondColor,
                    selectedIndex: selectedIndex,
                  ),
                ),
              ),
              for (var i = 0; i < axes.length; i++)
                () {
                  final at =
                      center + _direction(i, axes.length) * labelDistance;
                  return Positioned(
                    left: (at.dx - labelWidth / 2).clamp(
                      0.0,
                      width - labelWidth,
                    ),
                    top: at.dy - labelHeight / 2,
                    width: labelWidth,
                    height: labelHeight,
                    child: _AxisLabel(
                      axis: axes[i],
                      selected: i == selectedIndex,
                      onTap: () => onSelect(i),
                    ),
                  );
                }(),
            ],
          );
        },
      ),
    );
  }
}

/// Unit vector of corner [index], clockwise from the top.
Offset _direction(int index, int count) =>
    Offset.fromDirection(-math.pi / 2 + index * 2 * math.pi / count);

class _AxisLabel extends StatelessWidget {
  const _AxisLabel({
    required this.axis,
    required this.selected,
    required this.onTap,
  });

  final RadarAxis axis;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final caption = axis.caption;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                axis.label,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.3,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary,
                ),
              ),
              if (caption != null)
                Text(
                  caption,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  const _RadarPainter({
    required this.axes,
    required this.radius,
    required this.firstColor,
    required this.secondColor,
    required this.selectedIndex,
  });

  final List<RadarAxis> axes;
  final double radius;
  final Color firstColor;
  final Color secondColor;
  final int selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    Offset at(int i, double value) =>
        center + _direction(i, axes.length) * radius * value.clamp(0.0, 1.0);
    Path shape(double Function(RadarAxis) valueOf) => Path()
      ..addPolygon([
        for (var i = 0; i < axes.length; i++) at(i, valueOf(axes[i])),
      ], true);

    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final ring in const [1 / 3, 2 / 3, 1.0]) {
      grid.color = AppTheme.textMuted.withValues(alpha: ring == 1 ? 0.5 : 0.3);
      canvas.drawPath(shape((_) => ring), grid);
    }

    void drawShape(double Function(RadarAxis) valueOf, Color color) {
      final path = shape(valueOf);
      canvas
        ..drawPath(path, Paint()..color = color.withValues(alpha: 0.22))
        ..drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeJoin = StrokeJoin.round,
        );
    }

    drawShape((a) => a.first, firstColor);
    drawShape((a) => a.second, secondColor);

    void drawDot(double value, Color color) {
      final point = at(selectedIndex, value);
      canvas
        ..drawCircle(point, 6, Paint()..color = AppTheme.surfaceElevated)
        ..drawCircle(point, 4.5, Paint()..color = color);
    }

    drawDot(axes[selectedIndex].first, firstColor);
    drawDot(axes[selectedIndex].second, secondColor);
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.axes != axes ||
      old.radius != radius ||
      old.selectedIndex != selectedIndex ||
      old.firstColor != firstColor ||
      old.secondColor != secondColor;
}
