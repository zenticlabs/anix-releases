import 'dart:ui';

/// Draws the `d` of an SVG path, with every command but the quadratic ones.
Path parseSvgPath(String data) {
  final path = Path();
  final tokens = [for (final match in _token.allMatches(data)) match.group(0)!];
  var i = 0;
  var command = '';
  var at = Offset.zero, start = Offset.zero;
  Offset? control;

  double next() => double.parse(tokens[i++]);
  // The flags of an arc may be stuck to what follows: "01.16".
  bool flag() {
    final token = tokens[i];
    if (token.length > 1) {
      tokens[i] = token.substring(1);
    } else {
      i++;
    }
    return token.startsWith('1');
  }

  while (i < tokens.length) {
    if (_letter.hasMatch(tokens[i])) command = tokens[i++];
    final isRelative = command == command.toLowerCase();
    Offset point() {
      final to = Offset(next(), next());
      return isRelative ? at + to : to;
    }

    Offset? nextControl;
    switch (command.toUpperCase()) {
      case 'M':
        at = start = point();
        path.moveTo(at.dx, at.dy);
        // Further pairs are lines.
        command = isRelative ? 'l' : 'L';
      case 'L':
        at = point();
        path.lineTo(at.dx, at.dy);
      case 'H':
        at = Offset(isRelative ? at.dx + next() : next(), at.dy);
        path.lineTo(at.dx, at.dy);
      case 'V':
        at = Offset(at.dx, isRelative ? at.dy + next() : next());
        path.lineTo(at.dx, at.dy);
      case 'C' || 'S':
        final first = command.toUpperCase() == 'C'
            ? point()
            : control == null
            ? at
            : at * 2 - control;
        final second = point();
        final to = point();
        path.cubicTo(first.dx, first.dy, second.dx, second.dy, to.dx, to.dy);
        nextControl = second;
        at = to;
      case 'A':
        final radius = Radius.elliptical(next(), next());
        final rotation = next();
        final isLarge = flag(), isClockwise = flag();
        at = point();
        path.arcToPoint(
          at,
          radius: radius,
          rotation: rotation,
          largeArc: isLarge,
          clockwise: isClockwise,
        );
      case 'Z':
        path.close();
        at = start;
      default:
        throw FormatException('Unknown path command', data);
    }
    control = nextControl;
  }
  return path;
}

final _letter = RegExp('[A-Za-z]');
final _token = RegExp(r'[A-Za-z]|-?(?:\d+\.?\d*|\.\d+)');
