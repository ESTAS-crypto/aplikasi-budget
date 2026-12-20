import 'package:flutter/material.dart';

/// Kilau gradien putih dari atas ke transparan (gaya tombol permen Sakura).
class TopGlossPainter extends CustomPainter {
  final double radius;
  final double borderWidth;
  final double opacity;

  const TopGlossPainter({
    required this.radius,
    required this.borderWidth,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0 || size.width <= 0 || size.height <= 0) return;
    final inset = borderWidth;
    final inner = Rect.fromLTWH(
      inset,
      inset,
      (size.width - inset * 2).clamp(0.0, size.width),
      (size.height - inset * 2).clamp(0.0, size.height),
    );
    if (inner.width <= 0 || inner.height <= 0) return;

    final clip = RRect.fromRectAndRadius(
      inner,
      Radius.circular((radius - inset).clamp(0.0, 999.0)),
    );
    canvas.save();
    canvas.clipRRect(clip);
    final gloss = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0.0, 0.55],
        colors: [
          Colors.white.withValues(alpha: opacity.clamp(0.0, 1.0)),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(inner);
    canvas.drawRect(inner, gloss);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant TopGlossPainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.borderWidth != borderWidth ||
      oldDelegate.opacity != opacity;
}

/// Garis kilau tipis di bagian dalam atas (inset highlight ala Sakura Pink).
class InnerTopHighlightPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double inset;
  final double height;

  const InnerTopHighlightPainter({
    required this.color,
    required this.radius,
    required this.inset,
    this.height = 3.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= inset * 2 || size.height <= inset * 2) return;
    final inner = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    final clip = RRect.fromRectAndRadius(
      inner,
      Radius.circular((radius - inset).clamp(0.0, 999.0)),
    );
    canvas.save();
    canvas.clipRRect(clip);
    canvas.drawRect(
      Rect.fromLTWH(inner.left, inner.top, inner.width, height),
      Paint()..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant InnerTopHighlightPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.inset != inset ||
      oldDelegate.height != height;
}
