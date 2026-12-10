import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The Teach Trade app icon: a navy tile with two exchange arrows.
/// [detailed] adds the thin ring, crosshair and glow used on the splash.
class TeachTradeLogo extends StatelessWidget {
  const TeachTradeLogo({super.key, this.size = 124, this.detailed = false});

  final double size;
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(size * 0.24),
        boxShadow: detailed
            ? [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.22),
                  blurRadius: 32,
                  offset: const Offset(0, 12),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _LogoPainter(
          upColor: scheme.primaryFixedDim,
          downColor: scheme.onPrimary,
          detailColor: scheme.onPrimary.withValues(alpha: 0.10),
          detailed: detailed,
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter({
    required this.upColor,
    required this.downColor,
    required this.detailColor,
    required this.detailed,
  });

  final Color upColor;
  final Color downColor;
  final Color detailColor;
  final bool detailed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final center = size.center(Offset.zero);

    if (detailed) {
      final detail = Paint()
        ..color = detailColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawCircle(center, w * 0.36, detail);
      _dashedLine(canvas, Offset(center.dx, 0), Offset(center.dx, w), detail);
      _dashedLine(canvas, Offset(0, center.dy), Offset(w, center.dy), detail);
    }

    final side = w * (detailed ? 0.26 : 0.34);
    final gap = w * (detailed ? 0.07 : 0.06);
    final x = center.dx - side / 2;
    final stroke = side / 16 * 2.6;

    Paint arrowPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    _drawCornerArrow(
      canvas,
      Offset(x, center.dy - gap / 2 - side),
      side,
      arrowPaint(upColor),
      up: true,
    );
    _drawCornerArrow(
      canvas,
      Offset(x, center.dy + gap / 2),
      side,
      arrowPaint(downColor),
      up: false,
    );
  }

  /// Draws a "corner arrow" on a 16x16 grid scaled to [side].
  /// up = true  -> starts bottom-left, turns up and right.
  /// up = false -> starts top-right, turns down and left.
  void _drawCornerArrow(
    Canvas canvas,
    Offset origin,
    double side,
    Paint paint, {
    required bool up,
  }) {
    final s = side / 16;
    final path = Path();

    void moveTo(double x, double y) =>
        path.moveTo(origin.dx + x * s, origin.dy + y * s);
    void lineTo(double x, double y) =>
        path.lineTo(origin.dx + x * s, origin.dy + y * s);
    void arcTo(double x, double y) => path.arcToPoint(
      Offset(origin.dx + x * s, origin.dy + y * s),
      radius: Radius.circular(4 * s),
    );

    if (up) {
      moveTo(0, 16);
      lineTo(0, 9);
      arcTo(4, 5);
      lineTo(16, 5);
      moveTo(11, 10);
      lineTo(16, 5);
      lineTo(11, 0);
    } else {
      moveTo(16, 0);
      lineTo(16, 7);
      arcTo(12, 11);
      lineTo(0, 11);
      moveTo(5, 6);
      lineTo(0, 11);
      lineTo(5, 16);
    }

    canvas.drawPath(path, paint);
  }

  void _dashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 3.0;
    const gap = 4.0;
    final total = (b - a).distance;
    if (total == 0) return;
    final dir = (b - a) / total;
    for (double d = 0; d < total; d += dash + gap) {
      canvas.drawLine(a + dir * d, a + dir * math.min(d + dash, total), paint);
    }
  }

  @override
  bool shouldRepaint(_LogoPainter old) =>
      old.upColor != upColor ||
      old.downColor != downColor ||
      old.detailColor != detailColor ||
      old.detailed != detailed;
}
