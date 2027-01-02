import 'package:anix/ui/core/utils/svg_path.dart';
import 'package:flutter/material.dart';

/// The icons drawn for the list, on the icon sets' own grid and
/// stroke: a smaller lens with a real handle and a soft funnel.
enum MyListGlyph {
  search(
    'M10.75 4.5a6.25 6.25 0 1 0 0 12.5 6.25 6.25 0 1 0 0-12.5Z'
    'M15.3 15.3l4.45 4.45',
  ),
  filter(
    'M7 4.75h10a2.25 2.25 0 0 1 1.64 3.79L14.7 12.7a2.6 2.6 0 0 0-.7 1.78'
    'v2.77a2 2 0 0 1-4 0v-2.77a2.6 2.6 0 0 0-.7-1.78L5.36 8.54'
    'A2.25 2.25 0 0 1 7 4.75Z',
  ),
  close('M7 7l10 10M17 7l-10 10'),
  down('M7 10l5 5 5-5'),
  back('M14.5 6l-6 6 6 6'),

  /// Puts a title on the viewer's list.
  save(
    'M7.25 3.75h9.5A2.5 2.5 0 0 1 19.25 6.25v13.6l-7.25-4-7.25 4V6.25'
    'a2.5 2.5 0 0 1 2.5-2.5ZM12 7.4v5M9.5 9.9h5',
  ),

  /// The layouts: rows with their covers, lower ones, and covers.
  detailed(
    'M3 4h5v7h-5ZM10 5h11v2h-11ZM10 8.5h7v1.5h-7Z'
    'M3 13h5v7h-5ZM10 14h11v2h-11ZM10 17.5h7v1.5h-7Z',
    isFilled: true,
  ),
  compact(
    'M3 3.5h3v3.5h-3ZM8 4.5h13v1.5h-13ZM3 8h3v3.5h-3ZM8 9h13v1.5h-13Z'
    'M3 12.5h3v3.5h-3ZM8 13.5h13v1.5h-13ZM3 17h3v3.5h-3ZM8 18h13v1.5h-13Z',
    isFilled: true,
  ),
  grid(
    'M3 4h5v7h-5ZM3 13h5v7h-5Z'
    'M9.5 4h5v7h-5ZM9.5 13h5v7h-5Z'
    'M16 4h5v7h-5ZM16 13h5v7h-5Z',
    isFilled: true,
  );

  const MyListGlyph(this.path, {this.isFilled = false});

  final String path;
  final bool isFilled;
}

class MyListIcon extends StatelessWidget {
  const MyListIcon(
    this.glyph, {
    super.key,
    this.size = 24,
    required this.color,
    this.line = 1.5,
  });

  final MyListGlyph glyph;
  final double size;
  final Color color;

  /// How thick its line is, on a grid of 24.
  final double line;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: SvgIconPainter(
      fills: [if (glyph.isFilled) glyph.path],
      strokes: [if (!glyph.isFilled) glyph.path],
      color: color,
      line: line,
    ),
  );
}

/// An icon given as SVG paths on a grid of 24, drawn in one color.
class SvgIconPainter extends CustomPainter {
  const SvgIconPainter({
    this.fills = const [],
    this.strokes = const [],
    required this.color,
    this.line = 1.5,
  });

  final List<String> fills;
  final List<String> strokes;
  final Color color;
  final double line;

  static final Map<String, Path> _paths = {};

  static Path _path(String data) => _paths[data] ??= parseSvgPath(data);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = line
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    for (final path in fills) {
      canvas.drawPath(_path(path), fill);
    }
    for (final path in strokes) {
      canvas.drawPath(_path(path), stroke);
    }
  }

  @override
  bool shouldRepaint(SvgIconPainter old) =>
      old.color != color || old.strokes != strokes || old.fills != fills;
}
