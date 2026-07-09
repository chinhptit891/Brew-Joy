import 'package:flutter/material.dart';

/// A rounded container with a dashed border (used by the home "Ghi lại" banner
/// and the "Ghi lại đồ uống" photo picker).
class DashedContainer extends StatelessWidget {
  const DashedContainer({
    super.key,
    required this.child,
    this.radius = 16,
    this.dashWidth = 6,
    this.dashGap = 4,
    this.strokeWidth = 2,
    this.color = Colors.black,
    this.fill,
    this.padding,
  });

  final Widget child;
  final double radius;
  final double dashWidth;
  final double dashGap;
  final double strokeWidth;
  final Color color;
  final Color? fill;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRoundedPainter(
        radius: radius,
        dashWidth: dashWidth,
        dashGap: dashGap,
        strokeWidth: strokeWidth,
        color: color,
        fill: fill,
      ),
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: child,
      ),
    );
  }
}

class _DashedRoundedPainter extends CustomPainter {
  _DashedRoundedPainter({
    required this.radius,
    required this.dashWidth,
    required this.dashGap,
    required this.strokeWidth,
    required this.color,
    this.fill,
  });

  final double radius;
  final double dashWidth;
  final double dashGap;
  final double strokeWidth;
  final Color color;
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(radius);
    final rect = Offset.zero & size;
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, r));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color;
    if (fill != null) {
      final fillPaint = Paint()..style = PaintingStyle.fill..color = fill!;
      canvas.drawPath(path, fillPaint);
    }
    final metric = path.computeMetrics().first;
    final len = metric.length;
    var dist = 0.0;
    while (dist < len) {
      final next = dist + dashWidth;
      canvas.drawPath(metric.extractPath(dist, next), paint);
      dist = next + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.dashWidth != dashWidth ||
      old.dashGap != dashGap ||
      old.strokeWidth != strokeWidth ||
      old.fill != fill;
}
