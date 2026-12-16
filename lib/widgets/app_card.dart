import 'package:flutter/material.dart';

/// White card with a thin border and a soft black shadow, used for the
/// illustrations on the onboarding slides.
///
/// Use [shape] = [BoxShape.circle] for round cards (then [radius] is ignored).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    this.width,
    this.height,
    this.padding,
    this.radius = 20,
    this.shape = BoxShape.rectangle,
    this.shadowAlpha = 0.04,
    this.shadowBlur = 16,
    this.shadowOffsetY = 6,
    this.child,
  });

  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final BoxShape shape;
  final double shadowAlpha;
  final double shadowBlur;
  final double shadowOffsetY;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        shape: shape,
        borderRadius: shape == BoxShape.rectangle
            ? BorderRadius.circular(radius)
            : null,
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: shadowAlpha),
            blurRadius: shadowBlur,
            offset: Offset(0, shadowOffsetY),
          ),
        ],
      ),
      child: child,
    );
  }
}
