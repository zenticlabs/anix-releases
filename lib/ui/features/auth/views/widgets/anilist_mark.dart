import 'package:flutter/material.dart';

/// AniList's own mark in one [color].
class AniListMark extends StatelessWidget {
  const AniListMark({super.key, required this.color, this.size = 22});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _MarkPainter(color));
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color);

  final Color color;

  /// On a 24x24 grid.
  static final Path _path = Path()
    ..moveTo(24, 17.53)
    ..relativeLineTo(0, 2.421)
    ..relativeCubicTo(0, 0.71, -0.391, 1.101, -1.1, 1.101)
    ..relativeLineTo(-5, 0)
    ..relativeLineTo(-0.057, -0.165)
    ..lineTo(11.84, 3.736)
    ..relativeCubicTo(0.106, -0.502, 0.46, -0.788, 1.053, -0.788)
    ..relativeLineTo(2.422, 0)
    ..relativeCubicTo(0.71, 0, 1.1, 0.391, 1.1, 1.1)
    ..relativeLineTo(0, 12.38)
    ..lineTo(22.9, 16.428)
    ..relativeCubicTo(0.71, 0, 1.1, 0.392, 1.1, 1.101)
    ..close()
    ..moveTo(11.034, 2.947)
    ..relativeLineTo(6.337, 18.104)
    ..relativeLineTo(-4.918, 0)
    ..relativeLineTo(-1.052, -3.131)
    ..lineTo(6.019, 17.92)
    ..relativeLineTo(-1.077, 3.131)
    ..lineTo(0, 21.051)
    ..lineTo(6.361, 2.948)
    ..relativeLineTo(4.673, 0)
    ..close()
    ..moveTo(10.374, 13.907)
    ..relativeLineTo(-1.69, -5.014)
    ..relativeLineTo(-1.541, 5.015)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 24)
      ..drawPath(_path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => oldDelegate.color != color;
}
