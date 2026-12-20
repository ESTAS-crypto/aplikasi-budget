import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/putar_theme.dart';
import 'paw_painter.dart';

/// Pointer roda berbentuk cabai merah bertangkai hijau untuk Warung Senja (`viewBox 42x50`).
class ChiliPointerPainter extends CustomPainter {
  final Color bodyColor;
  final Color stemColor;
  final Color strokeColor;
  final double strokeWidth;

  const ChiliPointerPainter({
    this.bodyColor = const Color(0xFFE86E4B),
    this.stemColor = const Color(0xFF8FBF6A),
    this.strokeColor = const Color(0xFF3A1F14),
    this.strokeWidth = 3.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 42.0, size.height / 50.0);
    canvas.save();
    canvas.translate(
      (size.width - 42.0 * scale) / 2,
      (size.height - 50.0 * scale) / 2,
    );
    canvas.scale(scale, scale);

    final bodyFill = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.fill;
    final stemFill = Paint()
      ..color = stemColor
      ..style = PaintingStyle.fill;
    final outline = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Badan cabai: M21 48Q4 34 8 14Q11 7 21 8Q31 7 34 14Q38 34 21 48Z
    final bodyPath = Path()
      ..moveTo(21, 48)
      ..quadraticBezierTo(4, 34, 8, 14)
      ..quadraticBezierTo(11, 7, 21, 8)
      ..quadraticBezierTo(31, 7, 34, 14)
      ..quadraticBezierTo(38, 34, 21, 48)
      ..close();
    canvas.drawPath(bodyPath, bodyFill);
    canvas.drawPath(bodyPath, outline);

    // Tangkai hijau: M15 8Q15 1 21 1Q27 1 27 8Z
    final stemPath = Path()
      ..moveTo(15, 8)
      ..quadraticBezierTo(15, 1, 21, 1)
      ..quadraticBezierTo(27, 1, 27, 8)
      ..close();
    canvas.drawPath(stemPath, stemFill);
    canvas.drawPath(stemPath, outline);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ChiliPointerPainter oldDelegate) =>
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.stemColor != stemColor ||
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// Pointer roda berbentuk bintang laut kuning untuk Pantai Santai (`viewBox 46x46`).
class StarfishPointerPainter extends CustomPainter {
  final Color fillColor;
  final Color strokeColor;
  final double strokeWidth;
  final bool pointDown;

  const StarfishPointerPainter({
    this.fillColor = const Color(0xFFFFD166),
    this.strokeColor = const Color(0xFF0F2E4D),
    this.strokeWidth = 3.0,
    this.pointDown = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / 46.0;
    canvas.save();
    canvas.translate(
      (size.width - 46.0 * scale) / 2,
      (size.height - 46.0 * scale) / 2,
    );
    canvas.scale(scale, scale);

    if (pointDown) {
      canvas.translate(23, 23);
      canvas.rotate(math.pi);
      canvas.translate(-23, -23);
    }

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Bintang 5 sudut: M23 4l5 12 13 1-10 9 3 13-11-7-11 7 3-13-10-9 13-1Z
    final star = Path()
      ..moveTo(23, 4)
      ..lineTo(28, 16)
      ..lineTo(41, 17)
      ..lineTo(31, 26)
      ..lineTo(34, 39)
      ..lineTo(23, 32)
      ..lineTo(12, 39)
      ..lineTo(15, 26)
      ..lineTo(5, 17)
      ..lineTo(18, 16)
      ..close();

    canvas.drawPath(star, fillPaint);
    canvas.drawPath(star, strokePaint);

    // Titik tengah bintang laut
    canvas.drawCircle(
      const Offset(23, 22),
      2.5,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.fill,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant StarfishPointerPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.pointDown != pointDown;
}

/// Pointer roda berbentuk panah pixel merah berkontur untuk Arcade Retro (`viewBox 53x38`).
class PixelArrowPointerPainter extends CustomPainter {
  final Color fillColor;
  final Color inkColor;

  const PixelArrowPointerPainter({
    this.fillColor = const Color(0xFFFF5252),
    this.inkColor = const Color(0xFF1B1B3A),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 53.0;
    final sy = size.height / 38.0;
    canvas.save();
    canvas.scale(sx, sy);

    final outlinePaint = Paint()
      ..color = inkColor
      ..style = PaintingStyle.fill;
    final innerPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    // Kontur hitam bertingkat (sesuai ArBrand.dc.html)
    const outlineRects = <Rect>[
      Rect.fromLTWH(1, 0, 51, 10),
      Rect.fromLTWH(6, 7, 41, 10),
      Rect.fromLTWH(11, 14, 31, 10),
      Rect.fromLTWH(16, 21, 21, 10),
      Rect.fromLTWH(21, 28, 11, 10),
    ];
    for (final rect in outlineRects) {
      canvas.drawRect(rect, outlinePaint);
    }

    // Isi merah pixel bertingkat
    const fillRects = <Rect>[
      Rect.fromLTWH(4, 3, 45, 7),
      Rect.fromLTWH(9, 10, 35, 7),
      Rect.fromLTWH(14, 17, 25, 7),
      Rect.fromLTWH(19, 24, 15, 7),
      Rect.fromLTWH(24, 31, 5, 7),
    ];
    for (final rect in fillRects) {
      canvas.drawRect(rect, innerPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PixelArrowPointerPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor || oldDelegate.inkColor != inkColor;
}

/// Pointer roda berbentuk canting batik untuk Batik Sogan (`viewBox 40x54`).
class CantingPointerPainter extends CustomPainter {
  final Color inkColor;
  final Color waxColor;
  final Color potColor;

  const CantingPointerPainter({
    this.inkColor = const Color(0xFF3B2A1E),
    this.waxColor = const Color(0xFFE0B09A),
    this.potColor = const Color(0xFFD9A441),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 40.0, size.height / 54.0);
    canvas.save();
    canvas.translate(
      (size.width - 40.0 * scale) / 2,
      (size.height - 54.0 * scale) / 2,
    );
    canvas.scale(scale, scale);

    final outline = Paint()
      ..color = inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final waxRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(16, 1, 8, 20),
      const Radius.circular(3),
    );
    canvas.drawRRect(waxRect, Paint()..color = waxColor);
    canvas.drawRRect(waxRect, outline);

    final potRect = Rect.fromCenter(
      center: const Offset(20, 30),
      width: 26,
      height: 20,
    );
    canvas.drawOval(potRect, Paint()..color = potColor);
    canvas.drawOval(potRect, outline);

    canvas.drawLine(
      const Offset(20, 39),
      const Offset(20, 51),
      Paint()
        ..color = inkColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      const Offset(20, 52),
      1.6,
      Paint()..color = inkColor,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CantingPointerPainter oldDelegate) =>
      oldDelegate.inkColor != inkColor ||
      oldDelegate.waxColor != waxColor ||
      oldDelegate.potColor != potColor;
}

/// Pointer roda berbentuk sebutir padi untuk Sawah Teduh (`viewBox 40x52`).
class PadiPointerPainter extends CustomPainter {
  final Color grainColor;
  final Color strokeColor;

  const PadiPointerPainter({
    this.grainColor = const Color(0xFFF0D065),
    this.strokeColor = const Color(0xFF1F3B2A),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 40.0, size.height / 52.0);
    canvas.save();
    canvas.translate(
      (size.width - 40.0 * scale) / 2,
      (size.height - 52.0 * scale) / 2,
    );
    canvas.scale(scale, scale);

    final grainPath = Path()
      ..moveTo(20, 50)
      ..quadraticBezierTo(6, 36, 8, 18)
      ..quadraticBezierTo(10, 6, 20, 2)
      ..quadraticBezierTo(30, 6, 32, 18)
      ..quadraticBezierTo(34, 36, 20, 50)
      ..close();
    canvas.drawPath(grainPath, Paint()..color = grainColor);
    canvas.drawPath(
      grainPath,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(20, 6),
      const Offset(20, 44),
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PadiPointerPainter oldDelegate) =>
      oldDelegate.grainColor != grainColor ||
      oldDelegate.strokeColor != strokeColor;
}

/// Pointer roda berbentuk nyala lentera untuk Langit Candi (`viewBox 40x52`).
class FlamePointerPainter extends CustomPainter {
  final Color outerColor;
  final Color innerColor;
  final Color strokeColor;

  const FlamePointerPainter({
    this.outerColor = const Color(0xFFF7D774),
    this.innerColor = const Color(0xFFF6B26B),
    this.strokeColor = const Color(0xFF2C2A4E),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 40.0, size.height / 52.0);
    canvas.save();
    canvas.translate(
      (size.width - 40.0 * scale) / 2,
      (size.height - 52.0 * scale) / 2,
    );
    canvas.scale(scale, scale);

    final outerPath = Path()
      ..moveTo(20, 50)
      ..quadraticBezierTo(4, 36, 10, 18)
      ..quadraticBezierTo(14, 8, 20, 2)
      ..quadraticBezierTo(26, 8, 30, 18)
      ..quadraticBezierTo(36, 36, 20, 50)
      ..close();
    canvas.drawPath(outerPath, Paint()..color = outerColor);
    canvas.drawPath(
      outerPath,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final innerPath = Path()
      ..moveTo(20, 44)
      ..quadraticBezierTo(12, 36, 15, 24)
      ..quadraticBezierTo(18, 16, 20, 14)
      ..quadraticBezierTo(22, 16, 25, 24)
      ..quadraticBezierTo(28, 36, 20, 44)
      ..close();
    canvas.drawPath(
      innerPath,
      Paint()..color = innerColor.withValues(alpha: 0.7),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant FlamePointerPainter oldDelegate) =>
      oldDelegate.outerColor != outerColor ||
      oldDelegate.innerColor != innerColor ||
      oldDelegate.strokeColor != strokeColor;
}

/// Pointer roda berbentuk kelopak sakura untuk Sakura Pink (`viewBox 40x50`).
class PetalPointerPainter extends CustomPainter {
  final Color petalColor;
  final Color strokeColor;
  final Color highlightColor;

  const PetalPointerPainter({
    this.petalColor = const Color(0xFFFF79A7),
    this.strokeColor = const Color(0xFF5E2745),
    this.highlightColor = const Color(0xFFFFFDFE),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 40.0, size.height / 50.0);
    canvas.save();
    canvas.translate(
      (size.width - 40.0 * scale) / 2,
      (size.height - 50.0 * scale) / 2,
    );
    canvas.scale(scale, scale);

    final petalPath = Path()
      ..moveTo(20, 48)
      ..cubicTo(6, 38, 4, 16, 14, 8)
      ..quadraticBezierTo(20, 12, 26, 8)
      ..cubicTo(36, 16, 34, 38, 20, 48)
      ..close();
    canvas.drawPath(petalPath, Paint()..color = petalColor);
    canvas.drawPath(
      petalPath,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final vein = Path()
      ..moveTo(20, 38)
      ..cubicTo(13, 30, 13, 18, 17, 14);
    canvas.drawPath(
      vein,
      Paint()
        ..color = highlightColor.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PetalPointerPainter oldDelegate) =>
      oldDelegate.petalColor != petalColor ||
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.highlightColor != highlightColor;
}

/// Pointer roda berbentuk pedang katana untuk Samurai Kumo (`viewBox 36x66`).
class KatanaPointerPainter extends CustomPainter {
  final Color inkColor;
  final Color gripColor;
  final Color guardColor;
  final Color bladeColor;
  final Color ridgeColor;

  const KatanaPointerPainter({
    this.inkColor = const Color(0xFF0D0E11),
    this.gripColor = const Color(0xFFE0243B),
    this.guardColor = const Color(0xFFC9A24B),
    this.bladeColor = const Color(0xFFF2EFE6),
    this.ridgeColor = const Color(0xFF9AA0A8),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 36.0, size.height / 66.0);
    canvas.save();
    canvas.translate(
      (size.width - 36.0 * scale) / 2,
      (size.height - 66.0 * scale) / 2,
    );
    canvas.scale(scale, scale);

    final outline = Paint()
      ..color = inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final grip = RRect.fromRectAndRadius(
      const Rect.fromLTWH(14, 1, 8, 18),
      const Radius.circular(2),
    );
    canvas.drawRRect(grip, Paint()..color = gripColor);
    canvas.drawRRect(grip, outline);

    final wrap = Path()
      ..moveTo(14, 6)
      ..lineTo(22, 9)
      ..moveTo(14, 11)
      ..lineTo(22, 14);
    canvas.drawPath(
      wrap,
      Paint()
        ..color = inkColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    final guardRect = Rect.fromCenter(
      center: const Offset(18, 22),
      width: 25,
      height: 7.6,
    );
    canvas.drawOval(guardRect, Paint()..color = guardColor);
    canvas.drawOval(guardRect, outline);

    final bladePath = Path()
      ..moveTo(14, 25)
      ..lineTo(22, 25)
      ..lineTo(22, 54)
      ..lineTo(18, 65)
      ..lineTo(14, 54)
      ..close();
    canvas.drawPath(bladePath, Paint()..color = bladeColor);
    canvas.drawPath(bladePath, outline);

    canvas.drawLine(
      const Offset(18, 27),
      const Offset(18, 58),
      Paint()
        ..color = ridgeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant KatanaPointerPainter oldDelegate) =>
      oldDelegate.inkColor != inkColor ||
      oldDelegate.gripColor != gripColor ||
      oldDelegate.guardColor != guardColor ||
      oldDelegate.bladeColor != bladeColor ||
      oldDelegate.ridgeColor != ridgeColor;
}

/// Painter pointer serbaguna yang memilih wujud pointer lewat token [PutarTheme].
class WheelPointerPainter extends CustomPainter {
  final PutarTheme theme;

  const WheelPointerPainter({required this.theme});

  @override
  void paint(Canvas canvas, Size size) {
    switch (theme.pointerStyle) {
      case PutarIconStyle.kucing:
        PawPainter(
          fillColor: theme.primary,
          strokeColor: theme.ink,
          strokeWidth: 2.5,
          pointDown: true,
        ).paint(canvas, size);
        return;

      case PutarIconStyle.warungSenja:
        ChiliPointerPainter(
          bodyColor: theme.primary,
          stemColor: theme.success,
          strokeColor: theme.ink,
        ).paint(canvas, size);
        return;

      case PutarIconStyle.pantaiSantai:
        StarfishPointerPainter(
          fillColor: theme.secondary,
          strokeColor: theme.ink,
          pointDown: true,
        ).paint(canvas, size);
        return;

      case PutarIconStyle.arcadeRetro:
        PixelArrowPointerPainter(
          fillColor: theme.primary,
          inkColor: theme.ink,
        ).paint(canvas, size);
        return;

      case PutarIconStyle.batikSogan:
        CantingPointerPainter(
          inkColor: theme.ink,
          waxColor: theme.accentPink,
          potColor: theme.accentOrange,
        ).paint(canvas, size);
        return;

      case PutarIconStyle.sawahTeduh:
        PadiPointerPainter(
          grainColor: theme.secondary,
          strokeColor: theme.ink,
        ).paint(canvas, size);
        return;

      case PutarIconStyle.langitCandi:
        FlamePointerPainter(
          outerColor: theme.secondary,
          innerColor: theme.accentOrange,
          strokeColor: theme.ink,
        ).paint(canvas, size);
        return;

      case PutarIconStyle.sakuraPink:
        PetalPointerPainter(
          petalColor: theme.primary,
          strokeColor: theme.ink,
          highlightColor: theme.surface,
        ).paint(canvas, size);
        return;

      case PutarIconStyle.samuraiKumo:
        KatanaPointerPainter(
          inkColor: theme.onLight ?? theme.mascotNose,
          gripColor: theme.danger,
          guardColor: theme.secondary,
          bladeColor: theme.ink,
          ridgeColor: theme.accentBlue,
        ).paint(canvas, size);
        return;

      case PutarIconStyle.pasarMalam:
        final cx = size.width / 2;
        final halfWidth = size.width * 0.42;
        final topY = size.height * 0.08;
        final tipY = size.height * 0.94;
        final path = Path()
          ..moveTo(cx - halfWidth, topY)
          ..quadraticBezierTo(cx, topY - 4, cx + halfWidth, topY)
          ..lineTo(cx + 3.5, tipY - 5)
          ..quadraticBezierTo(cx, tipY, cx - 3.5, tipY - 5)
          ..close();
        canvas.drawPath(
          path,
          Paint()
            ..color = theme.primary
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(
          path,
          Paint()
            ..color = theme.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        );
        return;
    }
  }

  @override
  bool shouldRepaint(covariant WheelPointerPainter oldDelegate) =>
      oldDelegate.theme.id != theme.id ||
      oldDelegate.theme.pointerStyle != theme.pointerStyle ||
      oldDelegate.theme.primary != theme.primary ||
      oldDelegate.theme.secondary != theme.secondary ||
      oldDelegate.theme.ink != theme.ink;
}
