import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/putar_theme.dart';
import '../../core/painters/logo_painter.dart';
import '../../core/painters/mochi_painter.dart';
import '../../core/painters/paw_painter.dart';
import '../../core/painters/theme_mascot_painter.dart';
import '../../core/painters/wheel_decor_painter.dart';
import '../../core/utils/rupiah_formatter.dart';

/// CustomPainter untuk Roda Putar 300dp.
/// Roda digambar dengan CustomPainter, label di-cache, dibungkus RepaintBoundary,
/// tanpa saveLayer di loop animasi. Dekorasi roda dan pointer dipilih lewat token [PutarTheme].
class WheelPainter extends CustomPainter {
  final List<int> slots;
  final double rotationAngleDegrees;
  final Map<int, TextPainter> cachedTextPainters;
  final bool isMiniPreview;
  final double pointerFlickAngleDegrees;
  final PutarTheme theme;
  final bool paintHubMascot;
  final MochiExpression mochiExpression;
  final double decorPhase;

  WheelPainter({
    required this.slots,
    required this.rotationAngleDegrees,
    required this.cachedTextPainters,
    this.isMiniPreview = false,
    this.pointerFlickAngleDegrees = 0.0,
    this.theme = PutarTheme.pasarMalam,
    this.paintHubMascot = true,
    this.mochiExpression = MochiExpression.normal,
    this.decorPhase = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final s = size.width / 300.0;
    final totalSlots = slots.length;
    if (totalSlots == 0) return;

    // 0. Dekorasi luar roda bertema (sebelum roda agar berada di lapis belakang)
    if (!isMiniPreview) {
      _drawWheelDecoration(canvas, center, radius, s);
    }

    // Bayangan keras bawah roda bila tema menggunakannya (Kucing / Pantai: 0,7; Warung / Arcade: 6,6)
    if (theme.wheelShadowOffset != Offset.zero) {
      final shadowPaint = Paint()
        ..color = theme.shadowColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        center + theme.wheelShadowOffset * s,
        radius,
        shadowPaint,
      );
    }

    final segAngleRad = (2 * math.pi) / totalSlots;
    final segAngleDeg = 360.0 / totalSlots;

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final dividerPaint = Paint()
      ..color = theme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = isMiniPreview ? 2.5 : 3.0;

    final outerBorderPaint = Paint()
      ..color = theme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = isMiniPreview ? 3.5 : 5.0;

    // Simpan rotasi roda
    canvas.save();
    canvas.translate(center.dx, center.dy);
    // Offset -90 derajat agar irisan ke-0 dimulai dari puncak (12 o'clock)
    canvas.rotate((rotationAngleDegrees - 90) * math.pi / 180);

    // 1. Gambar irisan roda
    for (int i = 0; i < totalSlots; i++) {
      fillPaint.color = theme.getWheelColor(i);
      final startAngle = i * segAngleRad;

      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius),
        startAngle,
        segAngleRad,
        true,
        fillPaint,
      );

      final endX = radius * math.cos(startAngle);
      final endY = radius * math.sin(startAngle);
      canvas.drawLine(Offset.zero, Offset(endX, endY), dividerPaint);
    }

    // 2. Gambar label nominal di tiap irisan (hanya pada roda utama)
    if (!isMiniPreview) {
      for (int i = 0; i < totalSlots; i++) {
        final textPainter = cachedTextPainters[slots[i]];
        if (textPainter != null) {
          final midAngle = (i * segAngleDeg) + (segAngleDeg / 2);
          canvas.save();
          canvas.rotate(midAngle * math.pi / 180);

          final textDist = radius * 0.68;
          canvas.translate(textDist, 0);
          canvas.rotate(math.pi / 2);

          textPainter.paint(
            canvas,
            Offset(-textPainter.width / 2, -textPainter.height / 2),
          );

          canvas.restore();
        }
      }
    }

    canvas.restore();

    // 3. Border luar roda
    canvas.drawCircle(
      center,
      radius - (isMiniPreview ? 1.75 : 2.5),
      outerBorderPaint,
    );

    // Elemen hub tengah dan pointer hanya untuk roda interaktif utama
    if (!isMiniPreview) {
      // 4. Center Hub putih + logo / maskot tema di tengah
      final hubRadius =
          theme.mascot != null ? 38.0 * s : 34.0;
      final hubFillPaint = Paint()
        ..color = theme.surface
        ..style = PaintingStyle.fill;
      final hubBorderPaint = Paint()
        ..color = theme.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5;

      canvas.drawCircle(center, hubRadius, hubFillPaint);
      canvas.drawCircle(center, hubRadius, hubBorderPaint);

      final hubMascotPainter = mascotPainterForTheme(
        theme,
        expression: mochiExpression,
      );
      if (hubMascotPainter != null) {
        if (paintHubMascot) {
          canvas.save();
          final mascotSize = 52.0 * s;
          canvas.translate(
            center.dx - mascotSize / 2,
            center.dy - mascotSize / 2,
          );
          hubMascotPainter.paint(canvas, Size(mascotSize, mascotSize));
          canvas.restore();
        }
      } else if (paintHubMascot) {
        // Gambar logo Putar Jajan dengan token warna tema di dalam hub
        canvas.save();
        final logoSize =
            theme.iconStyle == PutarIconStyle.pasarMalam ? 38.0 : 38.0 * s;
        canvas.translate(center.dx - logoSize / 2, center.dy - logoSize / 2);
        LogoPainter(
          wheelColor: theme.primary,
          sliceColor: theme.secondary,
          inkColor: theme.ink,
          hubColor: theme.surface,
          coinColor: theme.ink,
          strokeWidthRatio: 4.0,
        ).paint(canvas, Size(logoSize, logoSize));
        canvas.restore();
      }

      // 5. Pointer atas (posisi 12 jam) dengan efek pantul / flick
      canvas.save();
      final topAnchorOffset = switch (theme.pointerStyle) {
        PutarIconStyle.pantaiSantai || PutarIconStyle.arcadeRetro => 30.0 * s,
        PutarIconStyle.warungSenja => 22.0 * s,
        PutarIconStyle.batikSogan ||
        PutarIconStyle.sawahTeduh ||
        PutarIconStyle.langitCandi =>
          24.0 * s,
        PutarIconStyle.sakuraPink || PutarIconStyle.samuraiKumo => 28.0 * s,
        PutarIconStyle.kucing || PutarIconStyle.pasarMalam => 14.0 * s,
      };
      final topAnchor = Offset(center.dx, center.dy - radius - topAnchorOffset);
      canvas.translate(topAnchor.dx, topAnchor.dy);
      canvas.rotate(pointerFlickAngleDegrees * math.pi / 180);
      canvas.translate(-topAnchor.dx, -topAnchor.dy);
      _drawThemedPointer(canvas, center, radius, s);
      canvas.restore();
    }
  }

  void _drawWheelDecoration(
    Canvas canvas,
    Offset center,
    double radius,
    double s,
  ) {
    switch (theme.wheelDecor) {
      case PutarWheelDecor.none:
        return;
      case PutarWheelDecor.ears:
        _drawWheelEars(canvas, center, radius, s);
        return;
      case PutarWheelDecor.bulbs:
        _drawWheelBulbs(canvas, center, radius, s);
        return;
      case PutarWheelDecor.lifebuoy:
        _drawLifebuoy(canvas, center, radius, s);
        return;
      case PutarWheelDecor.arcadeFrame:
        _drawArcadeFrame(canvas, center, s);
        return;
      case PutarWheelDecor.beadRing:
        _drawBeadRing(canvas, center, radius, s);
        return;
      case PutarWheelDecor.wovenTray:
        _drawWovenTray(canvas, center, radius, s);
        return;
      case PutarWheelDecor.stupaDomes:
        _drawStupaDomes(canvas, center, radius, s);
        return;
      case PutarWheelDecor.sakuraRing:
        _drawSakuraRing(canvas, center, radius, s);
        return;
      case PutarWheelDecor.taikoDrum:
        _drawTaikoDrum(canvas, center, radius, s);
        return;
    }
  }

  void _drawBeadRing(Canvas canvas, Offset center, double radius, double s) {
    final outerRadius = radius + 16.0 * s;
    final rect = Rect.fromCircle(center: center, radius: outerRadius);
    const segments = 30;
    const sweep = (2 * math.pi) / segments;
    final goldPaint = Paint()
      ..color = const Color(0xFFD9A441)
      ..style = PaintingStyle.fill;
    final darkPaint = Paint()
      ..color = theme.ink
      ..style = PaintingStyle.fill;
    for (int i = 0; i < segments; i++) {
      canvas.drawArc(
        rect,
        -math.pi / 2 + i * sweep,
        sweep + 0.002,
        true,
        i.isEven ? goldPaint : darkPaint,
      );
    }
    canvas.drawCircle(
      center,
      outerRadius - 1.5 * s,
      Paint()
        ..color = theme.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0 * s,
    );
  }

  void _drawWovenTray(Canvas canvas, Offset center, double radius, double s) {
    final outerRadius = radius + 16.0 * s;
    final rect = Rect.fromCircle(center: center, radius: outerRadius);
    const segments = 20;
    const sweep = (2 * math.pi) / segments;
    final lightPaint = Paint()
      ..color = const Color(0xFFE3B866)
      ..style = PaintingStyle.fill;
    final darkPaint = Paint()
      ..color = const Color(0xFFC48E3E)
      ..style = PaintingStyle.fill;
    for (int i = 0; i < segments; i++) {
      canvas.drawArc(
        rect,
        -math.pi / 2 + i * sweep,
        sweep + 0.002,
        true,
        i.isEven ? lightPaint : darkPaint,
      );
    }
    canvas.drawCircle(
      center,
      outerRadius - 2.0 * s,
      Paint()
        ..color = theme.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0 * s,
    );
  }

  void _drawStupaDomes(Canvas canvas, Offset center, double radius, double s) {
    final outerRadius = radius + 16.0 * s;
    // Lingkaran cahaya lembut (box-shadow 0 0 26px #F7D774)
    canvas.drawCircle(
      center,
      outerRadius,
      Paint()
        ..color = theme.secondary
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 13.0 * s),
    );
    canvas.drawCircle(
      center,
      outerRadius,
      Paint()..color = const Color(0xFFB9A2E3).withValues(alpha: 0.2),
    );

    const domeCount = 16;
    final domeRadius = 159.0 * s;
    const fillColor = Color(0xFFB9A2E3);
    for (int i = 0; i < domeCount; i++) {
      final angle = (2 * math.pi * i) / domeCount;
      final dx = center.dx + domeRadius * math.cos(angle);
      final dy = center.dy + domeRadius * math.sin(angle);
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(angle + math.pi / 2);
      canvas.scale(s, s);

      const left = -9.0;
      const top = -5.5;
      const right = 9.0;
      const bottom = 5.5;
      const rTopLeft = 7.9;
      const rTopRight = 10.1;
      final fillPath = Path()
        ..moveTo(left, bottom)
        ..lineTo(left, top + rTopLeft)
        ..arcToPoint(
          const Offset(left + rTopLeft, top),
          radius: const Radius.circular(rTopLeft),
        )
        ..lineTo(right - rTopRight, top)
        ..arcToPoint(
          const Offset(right, top + rTopRight),
          radius: const Radius.circular(rTopRight),
        )
        ..lineTo(right, bottom)
        ..close();
      canvas.drawPath(fillPath, Paint()..color = fillColor);
      final strokePath = Path()
        ..moveTo(left, bottom)
        ..lineTo(left, top + rTopLeft)
        ..arcToPoint(
          const Offset(left + rTopLeft, top),
          radius: const Radius.circular(rTopLeft),
        )
        ..lineTo(right - rTopRight, top)
        ..arcToPoint(
          const Offset(right, top + rTopRight),
          radius: const Radius.circular(rTopRight),
        )
        ..lineTo(right, bottom);
      canvas.drawPath(
        strokePath,
        Paint()
          ..color = theme.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();
    }
  }

  void _drawSakuraRing(Canvas canvas, Offset center, double radius, double s) {
    final outerRadius = radius + 16.0 * s;
    // Bayangan lembut pink
    canvas.drawCircle(
      center + Offset(0, 8.0 * s),
      outerRadius,
      Paint()
        ..color = theme.primary.withValues(alpha: 0.35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 9.0 * s),
    );
    canvas.drawCircle(
      center,
      outerRadius,
      Paint()..color = theme.accentPink,
    );
    canvas.drawCircle(
      center,
      outerRadius - 1.5 * s,
      Paint()
        ..color = theme.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0 * s,
    );

    const flowerCount = 16;
    final flowerRadius = 158.0 * s;
    final flowerScale = 18.0 * s / 20.0;
    const petalCenters = <Offset>[
      Offset(10, 5),
      Offset(14.8, 8.5),
      Offset(12.9, 14),
      Offset(7.1, 14),
      Offset(5.2, 8.5),
    ];
    final strokePaint = Paint()
      ..color = theme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * flowerScale
      ..strokeJoin = StrokeJoin.round;
    for (int i = 0; i < flowerCount; i++) {
      final angle = (2 * math.pi * i) / flowerCount;
      final dx = center.dx + flowerRadius * math.cos(angle);
      final dy = center.dy + flowerRadius * math.sin(angle);
      final petalPaint = Paint()
        ..color = i.isEven ? const Color(0xFFFFF6EE) : theme.primary;
      canvas.save();
      canvas.translate(dx, dy);
      canvas.scale(flowerScale, flowerScale);
      canvas.translate(-10, -10);
      for (final pc in petalCenters) {
        canvas.drawCircle(pc, 3.8, petalPaint);
        canvas.drawCircle(pc, 3.8, strokePaint);
      }
      canvas.drawCircle(
        const Offset(10, 10),
        2.0,
        Paint()..color = const Color(0xFFFFE08A),
      );
      canvas.drawCircle(const Offset(10, 10), 2.0, strokePaint);
      canvas.restore();
    }
  }

  void _drawTaikoDrum(Canvas canvas, Offset center, double radius, double s) {
    final outerRadius = radius + 16.0 * s;
    // Cincin luar merah (box-shadow 0 0 0 3px #E0243B)
    canvas.drawCircle(
      center,
      outerRadius + 3.0 * s,
      Paint()..color = theme.danger,
    );
    canvas.drawCircle(
      center,
      outerRadius,
      Paint()..color = const Color(0xFF050607),
    );
    canvas.drawCircle(
      center,
      outerRadius - 1.5 * s,
      Paint()
        ..color = theme.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0 * s,
    );

    const studCount = 20;
    final studOrbit = 158.0 * s;
    final studPaint = Paint()..color = theme.ink;
    for (int i = 0; i < studCount; i++) {
      final angle = (2 * math.pi * i) / studCount;
      final dx = center.dx + studOrbit * math.cos(angle);
      final dy = center.dy + studOrbit * math.sin(angle);
      canvas.drawCircle(Offset(dx, dy), 4.0 * s, studPaint);
    }
  }

  void _drawWheelEars(Canvas canvas, Offset center, double radius, double s) {
    final earSize = Size(64.0 * s, 64.0 * s);
    final topY = center.dy - radius - 26.0 * s;
    const earTilt = 14.0 * math.pi / 180;
    final earPainterLeft = WheelEarPainter(
      furColor: theme.mascotFur,
      innerEarColor: theme.mascotEarPink,
      strokeColor: theme.ink,
      strokeWidth: 4.0,
    );
    final earPainterRight = WheelEarPainter(
      furColor: theme.mascotFur,
      innerEarColor: theme.mascotEarPink,
      strokeColor: theme.ink,
      strokeWidth: 4.0,
      mirrorHorizontal: true,
    );

    final leftX = center.dx - radius + 14.0 * s;
    canvas.save();
    canvas.translate(leftX + earSize.width / 2, topY + earSize.height / 2);
    canvas.rotate(-earTilt);
    canvas.translate(-earSize.width / 2, -earSize.height / 2);
    earPainterLeft.paint(canvas, earSize);
    canvas.restore();

    final rightX = center.dx + radius - 14.0 * s - earSize.width;
    canvas.save();
    canvas.translate(rightX + earSize.width / 2, topY + earSize.height / 2);
    canvas.rotate(earTilt);
    canvas.translate(-earSize.width / 2, -earSize.height / 2);
    earPainterRight.paint(canvas, earSize);
    canvas.restore();
  }

  void _drawWheelBulbs(Canvas canvas, Offset center, double radius, double s) {
    const bulbCount = 20;
    final orbitRadius = radius + 16.0 * s;
    final bulbRadius = 6.0 * s;
    final borderPaint = Paint()
      ..color = theme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * s;

    for (int i = 0; i < bulbCount; i++) {
      final angle = (2 * math.pi * i) / bulbCount;
      final bx = center.dx + orbitRadius * math.cos(angle);
      final by = center.dy + orbitRadius * math.sin(angle);
      final bulbCenter = Offset(bx, by);
      final isEven = i.isEven;
      final phaseAlt = decorPhase >= 0.5;
      final isLit = phaseAlt ? !isEven : isEven;

      final glowPaint = Paint()
        ..color = theme.accentOrange.withValues(alpha: isLit ? 0.55 : 0.28)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5.0 * s);
      canvas.drawCircle(bulbCenter, bulbRadius + 2.0 * s, glowPaint);

      final fillPaint = Paint()
        ..color = isEven ? theme.secondary : theme.accentOrange
        ..style = PaintingStyle.fill;
      canvas.drawCircle(bulbCenter, bulbRadius, fillPaint);
      canvas.drawCircle(bulbCenter, bulbRadius, borderPaint);
    }
  }

  void _drawLifebuoy(Canvas canvas, Offset center, double radius, double s) {
    final outerRadius = radius + 18.0 * s;
    const stripeCount = 16;
    const stripeSweep = (2 * math.pi) / stripeCount;
    final rect = Rect.fromCircle(center: center, radius: outerRadius);

    // Mulai dari -90 deg (jam 12) dan bergantian Karang / Putih
    for (int i = 0; i < stripeCount; i++) {
      final start = -math.pi / 2 + i * stripeSweep;
      final fill = Paint()
        ..color = i.isEven ? theme.primary : theme.surface
        ..style = PaintingStyle.fill;
      canvas.drawArc(rect, start, stripeSweep + 0.004, true, fill);
    }

    canvas.drawCircle(
      center,
      outerRadius,
      Paint()
        ..color = theme.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0 * s,
    );
  }

  void _drawArcadeFrame(Canvas canvas, Offset center, double s) {
    final frameSide = 332.0 * s;
    final frameRect = Rect.fromCenter(
      center: center,
      width: frameSide,
      height: frameSide,
    );
    canvas.drawRect(
      frameRect,
      Paint()
        ..color = theme.ink
        ..style = PaintingStyle.fill,
    );

    final boltSize = 8.0 * s;
    final boltOffset = 6.0 * s;
    final boltPaint = Paint()
      ..color = theme.secondary
      ..style = PaintingStyle.fill;

    final bolts = <Rect>[
      Rect.fromLTWH(
        frameRect.left + boltOffset,
        frameRect.top + boltOffset,
        boltSize,
        boltSize,
      ),
      Rect.fromLTWH(
        frameRect.right - boltOffset - boltSize,
        frameRect.top + boltOffset,
        boltSize,
        boltSize,
      ),
      Rect.fromLTWH(
        frameRect.left + boltOffset,
        frameRect.bottom - boltOffset - boltSize,
        boltSize,
        boltSize,
      ),
      Rect.fromLTWH(
        frameRect.right - boltOffset - boltSize,
        frameRect.bottom - boltOffset - boltSize,
        boltSize,
        boltSize,
      ),
    ];
    for (final bolt in bolts) {
      canvas.drawRect(bolt, boltPaint);
    }
  }

  void _drawThemedPointer(
    Canvas canvas,
    Offset center,
    double radius,
    double s,
  ) {
    switch (theme.pointerStyle) {
      case PutarIconStyle.kucing:
        _drawPawPointer(canvas, center, radius, s);
        return;

      case PutarIconStyle.warungSenja:
        final size = Size(42.0 * s, 50.0 * s);
        canvas.save();
        canvas.translate(
          center.dx - size.width / 2,
          center.dy - radius - 22.0 * s,
        );
        ChiliPointerPainter(
          bodyColor: theme.primary,
          stemColor: theme.success,
          strokeColor: theme.ink,
        ).paint(canvas, size);
        canvas.restore();
        return;

      case PutarIconStyle.pantaiSantai:
        final size = Size(48.0 * s, 48.0 * s);
        canvas.save();
        canvas.translate(
          center.dx - size.width / 2,
          center.dy - radius - 30.0 * s,
        );
        StarfishPointerPainter(
          fillColor: theme.secondary,
          strokeColor: theme.ink,
          pointDown: true,
        ).paint(canvas, size);
        canvas.restore();
        return;

      case PutarIconStyle.arcadeRetro:
        final size = Size(51.0 * s, 38.0 * s);
        canvas.save();
        canvas.translate(
          center.dx - size.width / 2,
          center.dy - radius - 30.0 * s,
        );
        PixelArrowPointerPainter(
          fillColor: theme.primary,
          inkColor: theme.ink,
        ).paint(canvas, size);
        canvas.restore();
        return;

      case PutarIconStyle.batikSogan:
        final size = Size(40.0 * s, 54.0 * s);
        canvas.save();
        canvas.translate(
          center.dx - size.width / 2,
          center.dy - radius - 24.0 * s,
        );
        CantingPointerPainter(
          inkColor: theme.ink,
          waxColor: theme.accentPink,
          potColor: theme.accentOrange,
        ).paint(canvas, size);
        canvas.restore();
        return;

      case PutarIconStyle.sawahTeduh:
        final size = Size(40.0 * s, 52.0 * s);
        canvas.save();
        canvas.translate(
          center.dx - size.width / 2,
          center.dy - radius - 24.0 * s,
        );
        PadiPointerPainter(
          grainColor: theme.secondary,
          strokeColor: theme.ink,
        ).paint(canvas, size);
        canvas.restore();
        return;

      case PutarIconStyle.langitCandi:
        final size = Size(40.0 * s, 52.0 * s);
        canvas.save();
        canvas.translate(
          center.dx - size.width / 2,
          center.dy - radius - 24.0 * s,
        );
        FlamePointerPainter(
          outerColor: theme.secondary,
          innerColor: theme.accentOrange,
          strokeColor: theme.ink,
        ).paint(canvas, size);
        canvas.restore();
        return;

      case PutarIconStyle.sakuraPink:
        final size = Size(42.0 * s, 52.0 * s);
        canvas.save();
        canvas.translate(
          center.dx - size.width / 2,
          center.dy - radius - 28.0 * s,
        );
        PetalPointerPainter(
          petalColor: theme.primary,
          strokeColor: theme.ink,
          highlightColor: theme.surface,
        ).paint(canvas, size);
        canvas.restore();
        return;

      case PutarIconStyle.samuraiKumo:
        final size = Size(36.0 * s, 66.0 * s);
        canvas.save();
        canvas.translate(
          center.dx - size.width / 2,
          center.dy - radius - 28.0 * s,
        );
        KatanaPointerPainter(
          inkColor: theme.onLight ?? theme.mascotNose,
          gripColor: theme.danger,
          guardColor: theme.secondary,
          bladeColor: theme.ink,
          ridgeColor: theme.accentBlue,
        ).paint(canvas, size);
        canvas.restore();
        return;

      case PutarIconStyle.pasarMalam:
        _drawPointer(canvas, center, radius);
        return;
    }
  }

  void _drawPawPointer(Canvas canvas, Offset center, double radius, double s) {
    final pawSize = Size(42.0 * s, 42.0 * s);
    canvas.save();
    canvas.translate(
      center.dx - pawSize.width / 2,
      center.dy - radius - 14.0 * s,
    );
    PawPainter(
      fillColor: theme.primary,
      strokeColor: theme.ink,
      strokeWidth: 2.5,
      pointDown: true,
    ).paint(canvas, pawSize);
    canvas.restore();
  }

  void _drawPointer(Canvas canvas, Offset center, double radius) {
    final pointerPaint = Paint()
      ..color = theme.primary
      ..style = PaintingStyle.fill;

    final pointerBorderPaint = Paint()
      ..color = theme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final tipY = center.dy - radius + 22.0;
    final topY = center.dy - radius - 14.0;
    const halfWidth = 16.0;

    final pointerPath = Path();
    pointerPath.moveTo(center.dx - halfWidth, topY);
    pointerPath.quadraticBezierTo(center.dx, topY - 5, center.dx + halfWidth, topY);
    pointerPath.lineTo(center.dx + 4, tipY - 5);
    pointerPath.quadraticBezierTo(center.dx, tipY, center.dx - 4, tipY - 5);
    pointerPath.close();

    canvas.drawPath(pointerPath, pointerPaint);
    canvas.drawPath(pointerPath, pointerBorderPaint);
  }

  @override
  bool shouldRepaint(covariant WheelPainter oldDelegate) {
    return oldDelegate.rotationAngleDegrees != rotationAngleDegrees ||
        oldDelegate.pointerFlickAngleDegrees != pointerFlickAngleDegrees ||
        oldDelegate.slots != slots ||
        oldDelegate.theme != theme ||
        oldDelegate.paintHubMascot != paintHubMascot ||
        oldDelegate.mochiExpression != mochiExpression ||
        oldDelegate.decorPhase != decorPhase;
  }

  /// Helper untuk membangun cache TextPainter label nominal sesuai tema aktif
  static Map<int, TextPainter> buildTextCache(
    List<int> amounts, {
    PutarTheme theme = PutarTheme.pasarMalam,
  }) {
    final Map<int, TextPainter> cache = {};
    for (final amount in amounts) {
      if (!cache.containsKey(amount)) {
        final tp = TextPainter(
          text: TextSpan(
            text: RupiahFormatter.formatCompact(amount),
            style: theme.wheelLabel.copyWith(
              color: theme.effectiveWheelLabelColor,
              fontWeight: theme.weightExtraBold,
              fontSize: 17,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        cache[amount] = tp;
      }
    }
    return cache;
  }
}
