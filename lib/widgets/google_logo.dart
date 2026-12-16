import 'package:flutter/material.dart';

class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  // Path data on a 48 x 48 grid.
  static final List<(Path, Color)> _shapes = [
    (
      _parseSvgPath(
        'M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 '
        '14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z',
      ),
      const Color(0xFFEA4335), // red
    ),
    (
      _parseSvgPath(
        'M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 '
        '5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z',
      ),
      const Color(0xFF4285F4), // blue
    ),
    (
      _parseSvgPath(
        'M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19'
        'C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z',
      ),
      const Color(0xFFFBBC05), // yellow
    ),
    (
      _parseSvgPath(
        'M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 '
        '2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z',
      ),
      const Color(0xFF34A853), // green
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    for (final (path, color) in _shapes) {
      canvas.drawPath(path, Paint()..color = color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GoogleLogoPainter oldDelegate) => false;
}

/// Minimal SVG path-data parser. Supports M m L l H h V v C c S s Z z, which
/// is all the Google logo needs.
Path _parseSvgPath(String data) {
  final path = Path();
  final tokens = RegExp(r'[A-Za-z]|-?(?:\d+\.?\d*|\.\d+)')
      .allMatches(data)
      .map((m) => m.group(0)!)
      .toList();
  final isCommand = RegExp(r'^[A-Za-z]$');

  var i = 0;
  double next() => double.parse(tokens[i++]);

  var cmd = 'M';
  double x = 0, y = 0; // current point
  double startX = 0, startY = 0; // start of the current sub-path
  double ctrlX = 0, ctrlY = 0; // last cubic control point (for S / s)
  var prevWasCubic = false;

  while (i < tokens.length) {
    if (isCommand.hasMatch(tokens[i])) {
      cmd = tokens[i++];
      if (cmd == 'z' || cmd == 'Z') {
        path.close();
        x = startX;
        y = startY;
        prevWasCubic = false;
        continue;
      }
    }

    var cubic = false;
    switch (cmd) {
      case 'M':
        x = next();
        y = next();
        path.moveTo(x, y);
        startX = x;
        startY = y;
        cmd = 'L';
      case 'm':
        x += next();
        y += next();
        path.moveTo(x, y);
        startX = x;
        startY = y;
        cmd = 'l';
      case 'L':
        x = next();
        y = next();
        path.lineTo(x, y);
      case 'l':
        x += next();
        y += next();
        path.lineTo(x, y);
      case 'H':
        x = next();
        path.lineTo(x, y);
      case 'h':
        x += next();
        path.lineTo(x, y);
      case 'V':
        y = next();
        path.lineTo(x, y);
      case 'v':
        y += next();
        path.lineTo(x, y);
      case 'C':
        {
          final x1 = next(), y1 = next(), x2 = next(), y2 = next();
          final ex = next(), ey = next();
          path.cubicTo(x1, y1, x2, y2, ex, ey);
          ctrlX = x2;
          ctrlY = y2;
          x = ex;
          y = ey;
          cubic = true;
        }
      case 'c':
        {
          final x1 = x + next(), y1 = y + next();
          final x2 = x + next(), y2 = y + next();
          final ex = x + next(), ey = y + next();
          path.cubicTo(x1, y1, x2, y2, ex, ey);
          ctrlX = x2;
          ctrlY = y2;
          x = ex;
          y = ey;
          cubic = true;
        }
      case 'S':
        {
          final x1 = prevWasCubic ? 2 * x - ctrlX : x;
          final y1 = prevWasCubic ? 2 * y - ctrlY : y;
          final x2 = next(), y2 = next();
          final ex = next(), ey = next();
          path.cubicTo(x1, y1, x2, y2, ex, ey);
          ctrlX = x2;
          ctrlY = y2;
          x = ex;
          y = ey;
          cubic = true;
        }
      case 's':
        {
          final x1 = prevWasCubic ? 2 * x - ctrlX : x;
          final y1 = prevWasCubic ? 2 * y - ctrlY : y;
          final x2 = x + next(), y2 = y + next();
          final ex = x + next(), ey = y + next();
          path.cubicTo(x1, y1, x2, y2, ex, ey);
          ctrlX = x2;
          ctrlY = y2;
          x = ex;
          y = ey;
          cubic = true;
        }
      default:
        throw FormatException('Unsupported SVG path command: $cmd');
    }
    prevWasCubic = cubic;
  }
  return path;
}
