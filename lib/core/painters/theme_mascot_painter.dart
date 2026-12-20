import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/putar_theme.dart';
import '../utils/sound_service.dart';
import 'mochi_painter.dart';

/// Mengembalikan [CustomPainter] maskot sesuai token [PutarTheme.mascot],
/// atau `null` bila tema aktif tidak memiliki maskot (mis. Pasar Malam).
CustomPainter? mascotPainterForTheme(
  PutarTheme theme, {
  MochiExpression expression = MochiExpression.normal,
  double blinkProgress = 0.0,
  double earTwitchAngle = 0.0,
  double bellSwingRadians = 0.0,
}) {
  switch (theme.mascot) {
    case PutarMascotKind.mochi:
      return MochiPainter.fromTheme(
        theme,
        expression: expression,
        blinkScaleY: (1.0 - 0.9 * blinkProgress).clamp(0.1, 1.0),
        earTwitchAngle: earTwitchAngle,
        bellSwingRadians: bellSwingRadians,
      );
    case PutarMascotKind.buMangkok:
      return BuMangkokPainter.fromTheme(
        theme,
        expression: expression,
        blinkProgress: blinkProgress,
      );
    case PutarMascotKind.kepi:
      return KepiPainter.fromTheme(
        theme,
        expression: expression,
        blinkProgress: blinkProgress,
      );
    case PutarMascotKind.pixelCoin:
      return PixelCoinPainter.fromTheme(
        theme,
        expression: expression,
        blinkProgress: blinkProgress,
      );
    case PutarMascotKind.siKendi:
      return SiKendiPainter.fromTheme(
        theme,
        expression: expression,
        blinkProgress: blinkProgress,
      );
    case PutarMascotKind.siCaping:
      return SiCapingPainter.fromTheme(
        theme,
        expression: expression,
        blinkProgress: blinkProgress,
      );
    case PutarMascotKind.siLentera:
      return SiLenteraPainter.fromTheme(
        theme,
        expression: expression,
        blinkProgress: blinkProgress,
      );
    case PutarMascotKind.hanaChan:
      return HanaChanPainter.fromTheme(
        theme,
        expression: expression,
        blinkProgress: blinkProgress,
      );
    case PutarMascotKind.siKabuto:
      return SiKabutoPainter.fromTheme(
        theme,
        expression: expression,
        blinkProgress: blinkProgress,
      );
    case null:
      return null;
  }
}

/// Label aksesibilitas TalkBack/VoiceOver untuk maskot tiap tema.
String mascotSemanticLabel(PutarTheme theme) {
  switch (theme.mascot) {
    case PutarMascotKind.mochi:
      return 'Mochi';
    case PutarMascotKind.buMangkok:
      return 'Bu Mangkok';
    case PutarMascotKind.kepi:
      return 'Kepi';
    case PutarMascotKind.pixelCoin:
      return 'Koin Pixel';
    case PutarMascotKind.siKendi:
      return 'Si Kendi';
    case PutarMascotKind.siCaping:
      return 'Si Caping';
    case PutarMascotKind.siLentera:
      return 'Si Lentera';
    case PutarMascotKind.hanaChan:
      return 'Hana-chan';
    case PutarMascotKind.siKabuto:
      return 'Si Kabuto';
    case null:
      return 'Maskot Putar Jajan';
  }
}

/// Maskot tema Warung Senja: Bu Mangkok (mangkok bakmi hangat ber-uap + sumpit).
class BuMangkokPainter extends CustomPainter {
  final Color ink;
  final Color bowlColor;
  final Color rimColor;
  final Color brothColor;
  final Color chopstickColor;
  final Color blushColor;
  final Color tearColor;
  final MochiExpression expression;
  final double blinkProgress;

  const BuMangkokPainter({
    this.ink = const Color(0xFF3E2723),
    this.bowlColor = const Color(0xFFFFF9F0),
    this.rimColor = const Color(0xFFE86E4B),
    this.brothColor = const Color(0xFFF4A63A),
    this.chopstickColor = const Color(0xFFF4A63A),
    this.blushColor = const Color(0xFFF7B7A3),
    this.tearColor = const Color(0xFF5FA8D3),
    this.expression = MochiExpression.normal,
    this.blinkProgress = 0.0,
  });

  factory BuMangkokPainter.fromTheme(
    PutarTheme theme, {
    MochiExpression expression = MochiExpression.normal,
    double blinkProgress = 0.0,
  }) {
    return BuMangkokPainter(
      ink: theme.ink,
      bowlColor: theme.surface,
      rimColor: theme.primary,
      brothColor: theme.accentOrange,
      chopstickColor: theme.accentOrange,
      blushColor: theme.mascotBlush,
      tearColor: theme.info,
      expression: expression,
      blinkProgress: blinkProgress,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    if (side <= 0) return;

    canvas.save();
    canvas.translate(
      (size.width - side) / 2,
      (size.height - side) / 2,
    );
    canvas.scale(side / 100.0, side / 100.0);

    // 1. Uap hangat di atas mangkok
    final steamAlpha =
        (expression == MochiExpression.sad ||
                expression == MochiExpression.sleepy)
            ? 0.45
            : 1.0;
    final steamPaint = Paint()
      ..color = ink.withValues(alpha: steamAlpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    for (final x in [30.0, 50.0, 70.0]) {
      final startY = x == 50.0 ? 24.0 : 26.0;
      final endY = x == 50.0 ? 8.0 : 12.0;
      final midY = (startY + endY) / 2;
      final path = Path()
        ..moveTo(x, startY)
        ..quadraticBezierTo(x - 5, midY, x, endY);
      canvas.drawPath(path, steamPaint);
    }

    // 2. Sepasang sumpit dengan garis luar ink agar kontras di atas warna apa pun
    final chopstickInk = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.8
      ..strokeCap = StrokeCap.round;
    final chopstickFill = Paint()
      ..color = chopstickColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(const Offset(66, 46), const Offset(94, 14), chopstickInk);
    canvas.drawLine(const Offset(74, 48), const Offset(97, 24), chopstickInk);
    canvas.drawLine(const Offset(66, 46), const Offset(94, 14), chopstickFill);
    canvas.drawLine(const Offset(74, 48), const Offset(97, 24), chopstickFill);

    // 3. Badan mangkok + pita bibir coral terpotong rapi di dalam kontur
    final bowlPath = Path()
      ..moveTo(10, 48)
      ..lineTo(90, 48)
      ..quadraticBezierTo(90, 84, 50, 90)
      ..quadraticBezierTo(10, 84, 10, 48)
      ..close();

    canvas.drawPath(
      bowlPath,
      Paint()
        ..color = bowlColor
        ..style = PaintingStyle.fill,
    );

    canvas.save();
    canvas.clipPath(bowlPath);
    final rimPath = Path()
      ..moveTo(10, 48)
      ..lineTo(90, 48)
      ..quadraticBezierTo(90, 58, 88, 64)
      ..lineTo(12, 64)
      ..quadraticBezierTo(10, 58, 10, 48)
      ..close();
    canvas.drawPath(
      rimPath,
      Paint()
        ..color = rimColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawLine(
      const Offset(10, 64),
      const Offset(90, 64),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    canvas.restore();

    final inkStroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(bowlPath, inkStroke);

    // 4. Kuah & gelombang mie
    final brothRect = Rect.fromCenter(
      center: const Offset(50, 48),
      width: 80,
      height: 18,
    );
    canvas.drawOval(
      brothRect,
      Paint()
        ..color = brothColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawOval(brothRect, inkStroke);

    final noodlePath = Path()
      ..moveTo(24, 48)
      ..relativeQuadraticBezierTo(6, -5, 12, 0)
      ..relativeQuadraticBezierTo(6, 5, 12, 0)
      ..relativeQuadraticBezierTo(6, -5, 12, 0)
      ..relativeQuadraticBezierTo(6, 5, 12, 0);
    canvas.drawPath(
      noodlePath,
      Paint()
        ..color = rimColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 5. Pipi merona
    final blushAlpha = expression == MochiExpression.sad ? 0.55 : 0.9;
    final blushPaint = Paint()
      ..color = blushColor.withValues(alpha: blushAlpha)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(28, 77), width: 12, height: 8),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(72, 77), width: 12, height: 8),
      blushPaint,
    );

    // 6. Ekspresi wajah
    _paintFace(canvas);

    canvas.restore();
  }

  void _paintFace(Canvas canvas) {
    final eyePaint = Paint()
      ..color = ink
      ..style = PaintingStyle.fill;
    final shinePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final mouthPaint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final blinkScaleY = (1.0 - blinkProgress).clamp(0.12, 1.0);

    switch (expression) {
      case MochiExpression.sad:
        for (final cx in [33.0, 57.0]) {
          final eyeArc = Path()
            ..moveTo(cx, 70)
            ..quadraticBezierTo(cx + 5, 76, cx + 10, 70);
          canvas.drawPath(eyeArc, mouthPaint);
        }
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(31, 76), width: 4, height: 5.5),
          Paint()..color = tearColor,
        );
        final frown = Path()
          ..moveTo(43, 81)
          ..quadraticBezierTo(50, 76, 57, 81);
        canvas.drawPath(frown, mouthPaint);
        break;
      case MochiExpression.sleepy:
        for (final cx in [38.0, 62.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(cx - 5, 70)
              ..quadraticBezierTo(cx, 73, cx + 5, 70),
            mouthPaint,
          );
        }
        canvas.drawLine(
          const Offset(46, 78),
          const Offset(54, 78),
          mouthPaint..strokeWidth = 2.6,
        );
        break;
      case MochiExpression.wow:
        for (final cx in [38.0, 62.0]) {
          canvas.drawCircle(Offset(cx, 70), 4.8, eyePaint);
          canvas.drawCircle(Offset(cx + 1.5, 68.5), 1.6, shinePaint);
        }
        canvas.drawCircle(const Offset(50, 79), 3.6, eyePaint);
        break;
      case MochiExpression.happy:
      case MochiExpression.normal:
        final radius = expression == MochiExpression.happy ? 4.7 : 4.5;
        if (expression == MochiExpression.normal && blinkScaleY <= 0.35) {
          for (final cx in [38.0, 62.0]) {
            canvas.drawLine(
              Offset(cx - 4.5, 70),
              Offset(cx + 4.5, 70),
              mouthPaint,
            );
          }
        } else {
          final h = radius * 2 *
              (expression == MochiExpression.happy ? 1.0 : blinkScaleY);
          for (final cx in [38.0, 62.0]) {
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(cx, 70),
                width: radius * 2,
                height: h,
              ),
              eyePaint,
            );
            canvas.drawCircle(
              Offset(cx + 1.5, 68.5),
              1.5,
              shinePaint,
            );
          }
        }
        final smileDepth = expression == MochiExpression.happy ? 86.0 : 85.0;
        final smile = Path()
          ..moveTo(43, 78)
          ..quadraticBezierTo(50, smileDepth, 57, 78);
        canvas.drawPath(smile, mouthPaint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant BuMangkokPainter oldDelegate) {
    return oldDelegate.ink != ink ||
        oldDelegate.bowlColor != bowlColor ||
        oldDelegate.rimColor != rimColor ||
        oldDelegate.brothColor != brothColor ||
        oldDelegate.chopstickColor != chopstickColor ||
        oldDelegate.blushColor != blushColor ||
        oldDelegate.tearColor != tearColor ||
        oldDelegate.expression != expression ||
        oldDelegate.blinkProgress != blinkProgress;
  }
}

/// Maskot tema Pantai Santai: Kepi (kepiting merah koral ceria).
class KepiPainter extends CustomPainter {
  final Color ink;
  final Color shellColor;
  final Color eyeWhiteColor;
  final Color blushColor;
  final Color tearColor;
  final MochiExpression expression;
  final double blinkProgress;

  const KepiPainter({
    this.ink = const Color(0xFF15324B),
    this.shellColor = const Color(0xFFFF7A66),
    this.eyeWhiteColor = const Color(0xFFFFFFFF),
    this.blushColor = const Color(0xFFFF9EB5),
    this.tearColor = const Color(0xFF2EA8D9),
    this.expression = MochiExpression.normal,
    this.blinkProgress = 0.0,
  });

  factory KepiPainter.fromTheme(
    PutarTheme theme, {
    MochiExpression expression = MochiExpression.normal,
    double blinkProgress = 0.0,
  }) {
    return KepiPainter(
      ink: theme.ink,
      shellColor: theme.primary,
      eyeWhiteColor: theme.surface,
      blushColor: theme.mascotBlush,
      tearColor: theme.info,
      expression: expression,
      blinkProgress: blinkProgress,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    if (side <= 0) return;

    canvas.save();
    canvas.translate(
      (size.width - side) / 2,
      (size.height - side) / 2,
    );
    canvas.scale(side / 100.0, side / 100.0);

    final legPaint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // 1. Kaki kiri & kanan
    canvas.drawLine(const Offset(24, 68), const Offset(11, 74), legPaint);
    canvas.drawLine(const Offset(26, 76), const Offset(16, 86), legPaint);
    canvas.drawLine(const Offset(76, 68), const Offset(89, 74), legPaint);
    canvas.drawLine(const Offset(74, 76), const Offset(84, 86), legPaint);

    // 2. Capit kiri & kanan
    final leftClaw = Path()
      ..moveTo(22, 44)
      ..quadraticBezierTo(6, 34, 12, 18)
      ..quadraticBezierTo(19, 22, 24, 32)
      ..quadraticBezierTo(28, 26, 35, 29)
      ..quadraticBezierTo(31, 40, 29, 48)
      ..close();
    final rightClaw = Path()
      ..moveTo(78, 44)
      ..quadraticBezierTo(94, 34, 88, 18)
      ..quadraticBezierTo(81, 22, 76, 32)
      ..quadraticBezierTo(72, 26, 65, 29)
      ..quadraticBezierTo(69, 40, 71, 48)
      ..close();

    final fillPaint = Paint()
      ..color = shellColor
      ..style = PaintingStyle.fill;
    final inkStroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(leftClaw, fillPaint);
    canvas.drawPath(leftClaw, inkStroke);
    canvas.drawPath(rightClaw, fillPaint);
    canvas.drawPath(rightClaw, inkStroke);

    // 3. Cangkang oval utama
    final shellRect = Rect.fromCenter(
      center: const Offset(50, 64),
      width: 60,
      height: 44,
    );
    canvas.drawOval(shellRect, fillPaint);
    canvas.drawOval(shellRect, inkStroke);

    // 4. Tangkai mata & bola mata putih
    canvas.drawLine(const Offset(40, 46), const Offset(40, 34), legPaint);
    canvas.drawLine(const Offset(60, 46), const Offset(60, 34), legPaint);

    final whiteFill = Paint()
      ..color = eyeWhiteColor
      ..style = PaintingStyle.fill;
    final eyeStroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    for (final cx in [40.0, 60.0]) {
      canvas.drawCircle(Offset(cx, 30), 7.5, whiteFill);
      canvas.drawCircle(Offset(cx, 30), 7.5, eyeStroke);
    }

    // 5. Pupil & kelopak berdasarkan ekspresi
    final pupilPaint = Paint()
      ..color = ink
      ..style = PaintingStyle.fill;
    final mouthStroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final blinkScaleY = (1.0 - blinkProgress).clamp(0.12, 1.0);
    switch (expression) {
      case MochiExpression.happy:
        for (final cx in [40.0, 60.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(cx - 4.2, 31.5)
              ..quadraticBezierTo(cx, 26.5, cx + 4.2, 31.5),
            mouthStroke..strokeWidth = 2.6,
          );
        }
        break;
      case MochiExpression.sleepy:
        for (final cx in [40.0, 60.0]) {
          canvas.drawLine(
            Offset(cx - 4.5, 30),
            Offset(cx + 4.5, 30),
            mouthStroke..strokeWidth = 2.6,
          );
        }
        break;
      case MochiExpression.sad:
        canvas.drawCircle(const Offset(41, 32.5), 3.0, pupilPaint);
        canvas.drawCircle(const Offset(59, 32.5), 3.0, pupilPaint);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(34, 38), width: 3.6, height: 5.0),
          Paint()..color = tearColor,
        );
        break;
      case MochiExpression.wow:
        canvas.drawCircle(const Offset(40, 30), 3.6, pupilPaint);
        canvas.drawCircle(const Offset(60, 30), 3.6, pupilPaint);
        break;
      case MochiExpression.normal:
        if (blinkScaleY <= 0.35) {
          for (final cx in [40.0, 60.0]) {
            canvas.drawLine(
              Offset(cx - 4.5, 30),
              Offset(cx + 4.5, 30),
              mouthStroke..strokeWidth = 2.6,
            );
          }
        } else {
          for (final cx in [41.0, 61.0]) {
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(cx, 31),
                width: 6.4,
                height: 6.4 * blinkScaleY,
              ),
              pupilPaint,
            );
          }
        }
        break;
    }

    // 6. Pipi merona
    final blushPaint = Paint()
      ..color = blushColor
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(31, 66), width: 11, height: 7.6),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(69, 66), width: 11, height: 7.6),
      blushPaint,
    );

    // 7. Mulut
    switch (expression) {
      case MochiExpression.sad:
        canvas.drawPath(
          Path()
            ..moveTo(42, 71)
            ..quadraticBezierTo(50, 65, 58, 71),
          mouthStroke..strokeWidth = 3.0,
        );
        break;
      case MochiExpression.wow:
        canvas.drawCircle(const Offset(50, 68), 3.6, pupilPaint);
        break;
      case MochiExpression.sleepy:
        canvas.drawLine(
          const Offset(46, 67),
          const Offset(54, 67),
          mouthStroke..strokeWidth = 2.6,
        );
        break;
      case MochiExpression.happy:
      case MochiExpression.normal:
        canvas.drawPath(
          Path()
            ..moveTo(42, 66)
            ..quadraticBezierTo(50, 74, 58, 66),
          mouthStroke..strokeWidth = 3.0,
        );
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant KepiPainter oldDelegate) {
    return oldDelegate.ink != ink ||
        oldDelegate.shellColor != shellColor ||
        oldDelegate.eyeWhiteColor != eyeWhiteColor ||
        oldDelegate.blushColor != blushColor ||
        oldDelegate.tearColor != tearColor ||
        oldDelegate.expression != expression ||
        oldDelegate.blinkProgress != blinkProgress;
  }
}

/// Bintang laut tersenyum untuk layar hasil Lolos Budget tema Pantai Santai.
class HappyStarfishPainter extends CustomPainter {
  final Color ink;
  final Color starColor;

  const HappyStarfishPainter({
    this.ink = const Color(0xFF15324B),
    this.starColor = const Color(0xFFFFD166),
  });

  factory HappyStarfishPainter.fromTheme(PutarTheme theme) {
    return HappyStarfishPainter(
      ink: theme.ink,
      starColor: theme.secondary,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    if (side <= 0) return;

    canvas.save();
    canvas.translate(
      (size.width - side) / 2,
      (size.height - side) / 2,
    );
    canvas.scale(side / 46.0, side / 46.0);

    final star = Path()
      ..moveTo(23, 3)
      ..relativeLineTo(5.5, 12)
      ..relativeLineTo(13, 1.2)
      ..relativeLineTo(-9.8, 8.7)
      ..relativeLineTo(3, 12.9)
      ..lineTo(23, 30.5)
      ..lineTo(11.3, 37.8)
      ..relativeLineTo(3, -12.9)
      ..relativeLineTo(-9.8, -8.7)
      ..relativeLineTo(13, -1.2)
      ..close();

    canvas.drawPath(
      star,
      Paint()
        ..color = starColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      star,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round,
    );

    final eyePaint = Paint()..color = ink;
    canvas.drawCircle(const Offset(19, 21), 2.0, eyePaint);
    canvas.drawCircle(const Offset(27, 21), 2.0, eyePaint);

    final smile = Path()
      ..moveTo(19.5, 26)
      ..quadraticBezierTo(23, 29.5, 26.5, 26);
    canvas.drawPath(
      smile,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HappyStarfishPainter oldDelegate) {
    return oldDelegate.ink != ink || oldDelegate.starColor != starColor;
  }
}

/// Maskot tema Arcade Retro: Koin Pixel 12x12 tajam tanpa anti-aliasing.
class PixelCoinPainter extends CustomPainter {
  final Color ink;
  final Color goldColor;
  final Color shineColor;
  final Color blushColor;
  final Color tearColor;
  final MochiExpression expression;
  final double blinkProgress;

  const PixelCoinPainter({
    this.ink = const Color(0xFF0A0F1F),
    this.goldColor = const Color(0xFFFFD400),
    this.shineColor = const Color(0xFFFFFFFF),
    this.blushColor = const Color(0xFFFF7AA8),
    this.tearColor = const Color(0xFF38BDF8),
    this.expression = MochiExpression.normal,
    this.blinkProgress = 0.0,
  });

  factory PixelCoinPainter.fromTheme(
    PutarTheme theme, {
    MochiExpression expression = MochiExpression.normal,
    double blinkProgress = 0.0,
  }) {
    return PixelCoinPainter(
      ink: theme.ink,
      goldColor: theme.secondary,
      shineColor: theme.surface,
      blushColor: theme.mascotBlush,
      tearColor: theme.info,
      expression: expression,
      blinkProgress: blinkProgress,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    if (side <= 0) return;

    final startX = (size.width - side) / 2;
    final startY = (size.height - side) / 2;
    final cell = side / 12.0;

    final paint = Paint()..isAntiAlias = false;

    void px(int c, int r, Color color) {
      paint.color = color;
      canvas.drawRect(
        Rect.fromLTWH(
          startX + c * cell,
          startY + r * cell,
          cell * 1.04,
          cell * 1.04,
        ),
        paint,
      );
    }

    // Siluet koin 12x12 sesuai ArBrand.dc.html
    for (int c = 3; c <= 8; c++) {
      px(c, 0, ink);
      px(c, 11, ink);
    }
    px(2, 1, ink);
    px(9, 1, ink);
    px(2, 10, ink);
    px(9, 10, ink);
    for (int c = 3; c <= 8; c++) {
      px(c, 1, goldColor);
      px(c, 10, goldColor);
    }

    px(1, 2, ink);
    px(10, 2, ink);
    px(1, 3, ink);
    px(10, 3, ink);
    for (int c = 2; c <= 9; c++) {
      px(c, 2, goldColor);
      px(c, 3, c == 3 ? shineColor : goldColor);
    }

    for (int r = 4; r <= 7; r++) {
      px(0, r, ink);
      px(11, r, ink);
      for (int c = 1; c <= 10; c++) {
        px(c, r, goldColor);
      }
    }

    // Pipi merona pada baris 7
    px(2, 7, blushColor);
    px(9, 7, blushColor);

    // Mata pada baris 5-6
    final eyesClosed =
        expression == MochiExpression.sleepy ||
        (expression == MochiExpression.normal &&
            (1.0 - blinkProgress) < 0.4);
    if (!eyesClosed) {
      px(3, 5, ink);
      px(8, 5, ink);
    }
    px(3, 6, ink);
    px(8, 6, ink);
    if (expression == MochiExpression.sad) {
      px(8, 7, tearColor);
    }

    // Baris 8-9: pinggiran & mulut sesuai ekspresi
    px(1, 8, ink);
    px(10, 8, ink);
    px(1, 9, ink);
    px(10, 9, ink);
    for (int c = 2; c <= 9; c++) {
      px(c, 8, goldColor);
      px(c, 9, goldColor);
    }

    switch (expression) {
      case MochiExpression.sad:
        px(5, 8, ink);
        px(6, 8, ink);
        px(4, 9, ink);
        px(7, 9, ink);
        break;
      case MochiExpression.wow:
        px(5, 8, ink);
        px(6, 8, ink);
        px(5, 9, ink);
        px(6, 9, ink);
        break;
      case MochiExpression.sleepy:
        px(5, 8, ink);
        px(6, 8, ink);
        break;
      case MochiExpression.happy:
      case MochiExpression.normal:
        px(4, 8, ink);
        px(7, 8, ink);
        px(5, 9, ink);
        px(6, 9, ink);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant PixelCoinPainter oldDelegate) {
    return oldDelegate.ink != ink ||
        oldDelegate.goldColor != goldColor ||
        oldDelegate.shineColor != shineColor ||
        oldDelegate.blushColor != blushColor ||
        oldDelegate.tearColor != tearColor ||
        oldDelegate.expression != expression ||
        oldDelegate.blinkProgress != blinkProgress;
  }
}

/// Menggambar path putus-putus (dash/gap) untuk sabuk emas Si Kendi.
void _paintDashedPath(
  Canvas canvas,
  Path path,
  Paint paint, {
  double dash = 2.0,
  double gap = 5.0,
}) {
  for (final metric in path.computeMetrics()) {
    double distance = 0.0;
    while (distance < metric.length) {
      final end = math.min(distance + dash, metric.length);
      canvas.drawPath(metric.extractPath(distance, end), paint);
      distance += dash + gap;
    }
  }
}

/// Maskot tema Batik Sogan: Si Kendi (kendi terakota berwajah, sabuk titik emas).
class SiKendiPainter extends CustomPainter {
  final Color ink;
  final Color bodyColor;
  final Color capColor;
  final Color beltColor;
  final Color blushColor;
  final Color shineColor;
  final MochiExpression expression;
  final double blinkProgress;

  const SiKendiPainter({
    this.ink = const Color(0xFF3B2A1E),
    this.bodyColor = const Color(0xFFD38262),
    this.capColor = const Color(0xFFD9A441),
    this.beltColor = const Color(0xFFE8C766),
    this.blushColor = const Color(0xFFE0B09A),
    this.shineColor = const Color(0xFFFBF3E2),
    this.expression = MochiExpression.normal,
    this.blinkProgress = 0.0,
  });

  factory SiKendiPainter.fromTheme(
    PutarTheme theme, {
    MochiExpression expression = MochiExpression.normal,
    double blinkProgress = 0.0,
  }) {
    return SiKendiPainter(
      ink: theme.ink,
      bodyColor: theme.primary,
      capColor: theme.accentOrange,
      beltColor: theme.secondary,
      blushColor: theme.mascotBlush,
      shineColor: theme.surface,
      expression: expression,
      blinkProgress: blinkProgress,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    if (side <= 0) return;
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 100.0, side / 100.0);

    final outline = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final bodyFill = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.fill;

    // 1. Corong kendi
    final spout = Path()
      ..moveTo(74, 56)
      ..quadraticBezierTo(92, 54, 95, 40)
      ..quadraticBezierTo(86, 42, 76, 50)
      ..close();
    canvas.drawPath(spout, bodyFill);
    canvas.drawPath(spout, outline);

    // 2. Pegangan kendi
    final handlePath = Path()
      ..moveTo(26, 56)
      ..quadraticBezierTo(6, 54, 10, 74)
      ..quadraticBezierTo(14, 84, 26, 78);
    canvas.drawPath(
      handlePath,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // 3. Badan kendi
    final body = Path()
      ..moveTo(34, 50)
      ..quadraticBezierTo(14, 62, 22, 80)
      ..quadraticBezierTo(30, 94, 50, 94)
      ..quadraticBezierTo(70, 94, 78, 80)
      ..quadraticBezierTo(86, 62, 66, 50)
      ..quadraticBezierTo(60, 42, 60, 30)
      ..lineTo(60, 24)
      ..lineTo(40, 24)
      ..lineTo(40, 30)
      ..quadraticBezierTo(40, 42, 34, 50)
      ..close();
    canvas.drawPath(body, bodyFill);
    canvas.drawPath(body, outline);

    // 4. Tutup emas
    final capRect = Rect.fromCenter(
      center: const Offset(50, 24),
      width: 26,
      height: 10,
    );
    canvas.drawOval(capRect, Paint()..color = capColor);
    canvas.drawOval(capRect, outline);

    // 5. Sabuk titik emas
    final beltPath = Path()
      ..moveTo(26, 78)
      ..quadraticBezierTo(50, 88, 74, 78);
    _paintDashedPath(
      canvas,
      beltPath,
      Paint()
        ..color = beltColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 6. Wajah
    _paintFace(canvas);
    canvas.restore();
  }

  void _paintFace(Canvas canvas) {
    final inkFill = Paint()
      ..color = ink
      ..style = PaintingStyle.fill;
    final inkStroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final shinePaint = Paint()..color = shineColor;
    final blushPaint = Paint()..color = blushColor;
    final blinkScaleY = (1.0 - blinkProgress).clamp(0.12, 1.0);

    void drawBlush() {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(32, 71), width: 10, height: 6.8),
        blushPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(68, 71), width: 10, height: 6.8),
        blushPaint,
      );
    }

    switch (expression) {
      case MochiExpression.sad:
        for (final cx in [35.0, 55.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(cx, 62)
              ..quadraticBezierTo(cx + 5, 68, cx + 10, 62),
            inkStroke,
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(44, 74)
            ..quadraticBezierTo(50, 69, 56, 74),
          inkStroke,
        );
        drawBlush();
        return;
      case MochiExpression.sleepy:
        for (final cx in [35.0, 55.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(cx, 62.5)
              ..quadraticBezierTo(cx + 5, 65.5, cx + 10, 62.5),
            inkStroke,
          );
        }
        canvas.drawLine(const Offset(45, 71), const Offset(55, 71), inkStroke);
        drawBlush();
        return;
      case MochiExpression.wow:
        for (final c in const [Offset(40, 62), Offset(60, 62)]) {
          canvas.drawCircle(c, 5.0, inkFill);
          canvas.drawCircle(c + const Offset(1.4, -1.4), 1.5, shinePaint);
        }
        canvas.drawCircle(const Offset(50, 73), 3.0, inkFill);
        drawBlush();
        return;
      case MochiExpression.happy:
        for (final c in const [Offset(40, 62), Offset(60, 62)]) {
          canvas.drawCircle(c, 4.5, inkFill);
          canvas.drawCircle(c + const Offset(1.4, -1.4), 1.4, shinePaint);
        }
        canvas.drawPath(
          Path()
            ..moveTo(44, 69.5)
            ..quadraticBezierTo(50, 76.5, 56, 69.5),
          inkStroke,
        );
        drawBlush();
        return;
      case MochiExpression.normal:
        if (blinkScaleY <= 0.35) {
          for (final cx in [40.0, 60.0]) {
            canvas.drawLine(
              Offset(cx - 4.2, 62),
              Offset(cx + 4.2, 62),
              inkStroke,
            );
          }
        } else {
          for (final cx in [40.0, 60.0]) {
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(cx, 62),
                width: 8.6,
                height: 8.6 * blinkScaleY,
              ),
              inkFill,
            );
            if (blinkScaleY > 0.6) {
              canvas.drawCircle(
                Offset(cx + 1.4, 62 - 1.4 * blinkScaleY),
                1.4,
                shinePaint,
              );
            }
          }
        }
        canvas.drawPath(
          Path()
            ..moveTo(44, 70)
            ..quadraticBezierTo(50, 76, 56, 70),
          inkStroke,
        );
        drawBlush();
        return;
    }
  }

  @override
  bool shouldRepaint(covariant SiKendiPainter oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.capColor != capColor ||
      oldDelegate.beltColor != beltColor ||
      oldDelegate.blushColor != blushColor ||
      oldDelegate.shineColor != shineColor ||
      oldDelegate.expression != expression ||
      oldDelegate.blinkProgress != blinkProgress;
}

/// Maskot tema Sawah Teduh: Si Caping (caping anyaman berwajah + batang padi).
class SiCapingPainter extends CustomPainter {
  final Color ink;
  final Color capColor;
  final Color faceColor;
  final Color grainColor;
  final Color stalkColor;
  final Color blushColor;
  final Color shineColor;
  final MochiExpression expression;
  final double blinkProgress;

  const SiCapingPainter({
    this.ink = const Color(0xFF1F3B2A),
    this.capColor = const Color(0xFFE3A24A),
    this.faceColor = const Color(0xFFF3CFA8),
    this.grainColor = const Color(0xFFF0D065),
    this.stalkColor = const Color(0xFF7DBB74),
    this.blushColor = const Color(0xFFE8A9A0),
    this.shineColor = const Color(0xFFF8FCF1),
    this.expression = MochiExpression.normal,
    this.blinkProgress = 0.0,
  });

  factory SiCapingPainter.fromTheme(
    PutarTheme theme, {
    MochiExpression expression = MochiExpression.normal,
    double blinkProgress = 0.0,
  }) {
    return SiCapingPainter(
      ink: theme.ink,
      capColor: theme.accentOrange,
      faceColor: const Color(0xFFF3CFA8),
      grainColor: theme.secondary,
      stalkColor: theme.success,
      blushColor: theme.mascotBlush,
      shineColor: theme.surface,
      expression: expression,
      blinkProgress: blinkProgress,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    if (side <= 0) return;
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 100.0, side / 100.0);

    final outline = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // 1. Batang padi melengkung di belakang
    canvas.drawPath(
      Path()
        ..moveTo(82, 94)
        ..quadraticBezierTo(92, 72, 84, 52),
      Paint()
        ..color = stalkColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );

    // 2. Dua butir padi
    _drawGrain(canvas, const Offset(86, 58), 25);
    _drawGrain(canvas, const Offset(80, 66), -25);

    // 3. Wajah bulat
    final faceRect = Rect.fromCenter(
      center: const Offset(50, 68),
      width: 50,
      height: 44,
    );
    canvas.drawOval(faceRect, Paint()..color = faceColor);
    canvas.drawOval(faceRect, outline);

    // 4. Caping anyaman
    final capPath = Path()
      ..moveTo(6, 48)
      ..lineTo(50, 6)
      ..lineTo(94, 48)
      ..quadraticBezierTo(50, 60, 6, 48)
      ..close();
    canvas.drawPath(capPath, Paint()..color = capColor);
    canvas.drawPath(capPath, outline);

    // 5. Rusuk caping
    final ribPaint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(const Offset(50, 6), const Offset(32, 52), ribPaint);
    canvas.drawLine(const Offset(50, 6), const Offset(68, 52), ribPaint);
    canvas.drawLine(const Offset(50, 6), const Offset(50, 56), ribPaint);
    canvas.drawPath(
      Path()
        ..moveTo(26, 26)
        ..quadraticBezierTo(50, 34, 74, 26),
      ribPaint,
    );

    // 6. Wajah
    _paintFace(canvas);
    canvas.restore();
  }

  void _drawGrain(Canvas canvas, Offset center, double angleDeg) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angleDeg * math.pi / 180);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: 7,
      height: 12,
    );
    canvas.drawOval(rect, Paint()..color = grainColor);
    canvas.drawOval(
      rect,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.restore();
  }

  void _paintFace(Canvas canvas) {
    final inkFill = Paint()..color = ink;
    final inkStroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final shinePaint = Paint()..color = shineColor;
    final blushPaint = Paint()..color = blushColor;
    final blinkScaleY = (1.0 - blinkProgress).clamp(0.12, 1.0);

    void drawBlush() {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(33, 75), width: 10, height: 6.8),
        blushPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(67, 75), width: 10, height: 6.8),
        blushPaint,
      );
    }

    switch (expression) {
      case MochiExpression.sad:
        for (final cx in [36.0, 54.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(cx, 66)
              ..quadraticBezierTo(cx + 5, 72, cx + 10, 66),
            inkStroke,
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(44, 78)
            ..quadraticBezierTo(50, 73, 56, 78),
          inkStroke,
        );
        drawBlush();
        return;
      case MochiExpression.sleepy:
        for (final cx in [36.0, 54.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(cx, 67)
              ..quadraticBezierTo(cx + 5, 70, cx + 10, 67),
            inkStroke,
          );
        }
        canvas.drawLine(const Offset(45, 76), const Offset(55, 76), inkStroke);
        drawBlush();
        return;
      case MochiExpression.wow:
        for (final c in const [Offset(41, 66), Offset(59, 66)]) {
          canvas.drawCircle(c, 4.8, inkFill);
          canvas.drawCircle(c + const Offset(1.3, -1.3), 1.4, shinePaint);
        }
        canvas.drawCircle(const Offset(50, 77), 3.0, inkFill);
        drawBlush();
        return;
      case MochiExpression.happy:
        for (final c in const [Offset(41, 66), Offset(59, 66)]) {
          canvas.drawCircle(c, 4.2, inkFill);
          canvas.drawCircle(c + const Offset(1.3, -1.3), 1.3, shinePaint);
        }
        canvas.drawPath(
          Path()
            ..moveTo(44, 73.5)
            ..quadraticBezierTo(50, 80.5, 56, 73.5),
          inkStroke,
        );
        drawBlush();
        return;
      case MochiExpression.normal:
        if (blinkScaleY <= 0.35) {
          for (final cx in [41.0, 59.0]) {
            canvas.drawLine(
              Offset(cx - 4.0, 66),
              Offset(cx + 4.0, 66),
              inkStroke,
            );
          }
        } else {
          for (final cx in [41.0, 59.0]) {
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(cx, 66),
                width: 8.0,
                height: 8.0 * blinkScaleY,
              ),
              inkFill,
            );
            if (blinkScaleY > 0.6) {
              canvas.drawCircle(
                Offset(cx + 1.3, 66 - 1.3 * blinkScaleY),
                1.3,
                shinePaint,
              );
            }
          }
        }
        canvas.drawPath(
          Path()
            ..moveTo(44, 74)
            ..quadraticBezierTo(50, 80, 56, 74),
          inkStroke,
        );
        drawBlush();
        return;
    }
  }

  @override
  bool shouldRepaint(covariant SiCapingPainter oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.capColor != capColor ||
      oldDelegate.faceColor != faceColor ||
      oldDelegate.grainColor != grainColor ||
      oldDelegate.stalkColor != stalkColor ||
      oldDelegate.blushColor != blushColor ||
      oldDelegate.shineColor != shineColor ||
      oldDelegate.expression != expression ||
      oldDelegate.blinkProgress != blinkProgress;
}

/// Maskot tema Langit Candi: Si Lentera (lentera bercahaya; redup saat sedih).
class SiLenteraPainter extends CustomPainter {
  final Color ink;
  final Color glowColor;
  final Color bodyColor;
  final Color bodyDimColor;
  final Color innerGlowColor;
  final Color blushColor;
  final Color shineColor;
  final MochiExpression expression;
  final double blinkProgress;

  const SiLenteraPainter({
    this.ink = const Color(0xFF2C2A4E),
    this.glowColor = const Color(0xFFF7D774),
    this.bodyColor = const Color(0xFFF7D774),
    this.bodyDimColor = const Color(0xFFF6B26B),
    this.innerGlowColor = const Color(0xFFF6B26B),
    this.blushColor = const Color(0xFFF2A6C4),
    this.shineColor = const Color(0xFFF8F5FD),
    this.expression = MochiExpression.normal,
    this.blinkProgress = 0.0,
  });

  factory SiLenteraPainter.fromTheme(
    PutarTheme theme, {
    MochiExpression expression = MochiExpression.normal,
    double blinkProgress = 0.0,
  }) {
    return SiLenteraPainter(
      ink: theme.ink,
      glowColor: theme.secondary,
      bodyColor: theme.secondary,
      bodyDimColor: theme.accentOrange,
      innerGlowColor: theme.accentOrange,
      blushColor: theme.mascotBlush,
      shineColor: theme.surface,
      expression: expression,
      blinkProgress: blinkProgress,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    if (side <= 0) return;
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 100.0, side / 100.0);

    final isSad = expression == MochiExpression.sad;
    final isSleepy = expression == MochiExpression.sleepy;

    // 1. Cahaya lentera (redup saat sedih)
    final glowAlpha = isSad ? 0.12 : (isSleepy ? 0.18 : 0.28);
    canvas.drawCircle(
      const Offset(50, 52),
      44,
      Paint()..color = glowColor.withValues(alpha: glowAlpha),
    );

    final outline = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final inkFill = Paint()
      ..color = ink
      ..style = PaintingStyle.fill;

    // 2. Pegangan atas
    canvas.drawPath(
      Path()
        ..moveTo(36, 22)
        ..quadraticBezierTo(50, 2, 64, 22),
      outline,
    );

    // 3. Tutup atas
    final capPath = Path()
      ..moveTo(30, 26)
      ..lineTo(70, 26)
      ..lineTo(63, 14)
      ..lineTo(37, 14)
      ..close();
    canvas.drawPath(capPath, inkFill);
    canvas.drawPath(capPath, outline);

    // 4. Badan lentera
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(30, 26, 40, 52),
      const Radius.circular(12),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()..color = isSad ? bodyDimColor : bodyColor,
    );
    canvas.drawRRect(bodyRect, outline);

    // 5. Cahaya dalam
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 52), width: 26, height: 38),
      Paint()..color = innerGlowColor.withValues(alpha: 0.35),
    );

    // 6. Alas bawah
    final basePath = Path()
      ..moveTo(32, 78)
      ..lineTo(68, 78)
      ..lineTo(64, 88)
      ..lineTo(36, 88)
      ..close();
    canvas.drawPath(basePath, inkFill);
    canvas.drawPath(basePath, outline);

    // 7. Sinar alas
    canvas.drawPath(
      Path()
        ..moveTo(50, 88)
        ..lineTo(50, 98)
        ..moveTo(43, 88)
        ..lineTo(41, 96)
        ..moveTo(57, 88)
        ..lineTo(59, 96),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    // 8. Wajah
    _paintFace(canvas, isSad: isSad, isSleepy: isSleepy);
    canvas.restore();
  }

  void _paintFace(
    Canvas canvas, {
    required bool isSad,
    required bool isSleepy,
  }) {
    final inkFill = Paint()
      ..color = ink
      ..style = PaintingStyle.fill;
    final inkStroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final shinePaint = Paint()..color = shineColor;
    final blushPaint = Paint()..color = blushColor;
    final blinkScaleY = (1.0 - blinkProgress).clamp(0.12, 1.0);

    void drawBlush() {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(34, 58), width: 10, height: 6.8),
        blushPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(66, 58), width: 10, height: 6.8),
        blushPaint,
      );
    }

    if (isSad) {
      for (final cx in [36.0, 54.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(cx, 50)
            ..quadraticBezierTo(cx + 5, 56, cx + 10, 50),
          inkStroke,
        );
      }
      canvas.drawPath(
        Path()
          ..moveTo(44, 60)
          ..quadraticBezierTo(50, 55, 56, 60),
        inkStroke,
      );
      drawBlush();
      return;
    }

    switch (expression) {
      case MochiExpression.sleepy:
        for (final cx in [36.0, 54.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(cx, 51)
              ..quadraticBezierTo(cx + 5, 54, cx + 10, 51),
            inkStroke,
          );
        }
        canvas.drawLine(const Offset(45, 59), const Offset(55, 59), inkStroke);
        drawBlush();
        return;
      case MochiExpression.wow:
        for (final c in const [Offset(41, 48), Offset(59, 48)]) {
          canvas.drawCircle(c, 4.9, inkFill);
          canvas.drawCircle(c + const Offset(1.4, -1.4), 1.5, shinePaint);
        }
        canvas.drawCircle(const Offset(50, 59), 2.8, inkFill);
        drawBlush();
        return;
      case MochiExpression.happy:
        for (final c in const [Offset(41, 48), Offset(59, 48)]) {
          canvas.drawCircle(c, 4.3, inkFill);
          canvas.drawCircle(c + const Offset(1.4, -1.4), 1.4, shinePaint);
        }
        canvas.drawPath(
          Path()
            ..moveTo(44, 55.5)
            ..quadraticBezierTo(50, 62.5, 56, 55.5),
          inkStroke,
        );
        drawBlush();
        return;
      case MochiExpression.normal:
        if (blinkScaleY <= 0.35) {
          for (final cx in [41.0, 59.0]) {
            canvas.drawLine(
              Offset(cx - 4.2, 48),
              Offset(cx + 4.2, 48),
              inkStroke,
            );
          }
        } else {
          for (final cx in [41.0, 59.0]) {
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(cx, 48),
                width: 8.4,
                height: 8.4 * blinkScaleY,
              ),
              inkFill,
            );
            if (blinkScaleY > 0.6) {
              canvas.drawCircle(
                Offset(cx + 1.4, 48 - 1.4 * blinkScaleY),
                1.4,
                shinePaint,
              );
            }
          }
        }
        canvas.drawPath(
          Path()
            ..moveTo(44, 56)
            ..quadraticBezierTo(50, 62, 56, 56),
          inkStroke,
        );
        drawBlush();
        return;
      case MochiExpression.sad:
        // Ditangani di atas.
        return;
    }
  }

  @override
  bool shouldRepaint(covariant SiLenteraPainter oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.glowColor != glowColor ||
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.bodyDimColor != bodyDimColor ||
      oldDelegate.innerGlowColor != innerGlowColor ||
      oldDelegate.blushColor != blushColor ||
      oldDelegate.shineColor != shineColor ||
      oldDelegate.expression != expression ||
      oldDelegate.blinkProgress != blinkProgress;
}

/// Maskot tema Sakura Pink: Hana-chan (bunga lima kelopak berwajah + pita).
class HanaChanPainter extends CustomPainter {
  final Color ink;
  final Color petalPrimary;
  final Color petalSecondary;
  final Color faceColor;
  final Color blushColor;
  final Color bowColor;
  final Color tearColor;
  final Color highlightColor;
  final MochiExpression expression;
  final double blinkProgress;

  const HanaChanPainter({
    this.ink = const Color(0xFF5E2745),
    this.petalPrimary = const Color(0xFFFF79A7),
    this.petalSecondary = const Color(0xFFFFB3CC),
    this.faceColor = const Color(0xFFFFF6EE),
    this.blushColor = const Color(0xFFFF79A7),
    this.bowColor = const Color(0xFFFFE27A),
    this.tearColor = const Color(0xFF8FCBFF),
    this.highlightColor = const Color(0xFFFFFDFE),
    this.expression = MochiExpression.normal,
    this.blinkProgress = 0.0,
  });

  factory HanaChanPainter.fromTheme(
    PutarTheme theme, {
    MochiExpression expression = MochiExpression.normal,
    double blinkProgress = 0.0,
  }) {
    return HanaChanPainter(
      ink: theme.ink,
      petalPrimary: theme.primary,
      petalSecondary: theme.accentPink,
      faceColor: theme.accentWarmSoft,
      blushColor: theme.primary,
      bowColor: theme.secondary,
      tearColor: theme.info,
      highlightColor: Colors.white,
      expression: expression,
      blinkProgress: blinkProgress,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    if (side <= 0) return;
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 100.0, side / 100.0);

    final outline = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // 1. Lima kelopak
    const petalAngles = <double>[0, 72, 144, 216, 288];
    for (int i = 0; i < petalAngles.length; i++) {
      _drawPetal(
        canvas,
        petalAngles[i],
        i.isEven ? petalPrimary : petalSecondary,
        outline,
      );
    }

    // 2. Wajah bulat krem
    final faceRect = Rect.fromCircle(center: const Offset(50, 52), radius: 25);
    canvas.drawOval(faceRect, Paint()..color = faceColor);
    canvas.drawOval(faceRect, outline);

    // 3. Fitur wajah
    _paintFace(canvas);

    // 4. Pita kecil di sisi atas
    canvas.save();
    canvas.translate(70, 16);
    canvas.rotate(18 * math.pi / 180);
    final bowFill = Paint()..color = bowColor;
    final leftWing = Path()
      ..moveTo(0, 0)
      ..lineTo(-9, -6)
      ..lineTo(-9, 6)
      ..close();
    final rightWing = Path()
      ..moveTo(0, 0)
      ..lineTo(9, -6)
      ..lineTo(9, 6)
      ..close();
    canvas.drawPath(leftWing, bowFill);
    canvas.drawPath(leftWing, outline);
    canvas.drawPath(rightWing, bowFill);
    canvas.drawPath(rightWing, outline);
    canvas.drawCircle(const Offset(0, 0), 3.0, Paint()..color = petalPrimary);
    canvas.drawCircle(const Offset(0, 0), 3.0, outline);
    canvas.restore();

    // 5. Dua bintang kilau
    final sparkleWhite = Path()
      ..moveTo(12, 22)
      ..relativeLineTo(1.6, 4)
      ..relativeLineTo(4, 1.6)
      ..relativeLineTo(-4, 1.6)
      ..lineTo(12, 33)
      ..relativeLineTo(-1.6, -3.8)
      ..relativeLineTo(-4, -1.6)
      ..relativeLineTo(4, -1.6)
      ..close();
    canvas.drawPath(
      sparkleWhite,
      Paint()..color = highlightColor,
    );
    canvas.drawPath(
      sparkleWhite,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round,
    );

    final sparkleGold = Path()
      ..moveTo(90, 70)
      ..relativeLineTo(1.2, 3)
      ..relativeLineTo(3, 1.2)
      ..relativeLineTo(-3, 1.2)
      ..lineTo(90, 78.4)
      ..relativeLineTo(-1.2, -2.8)
      ..relativeLineTo(-3, -1.2)
      ..relativeLineTo(3, -1.2)
      ..close();
    canvas.drawPath(sparkleGold, Paint()..color = bowColor);
    canvas.drawPath(
      sparkleGold,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.restore();
  }

  void _drawPetal(Canvas canvas, double angleDeg, Color color, Paint outline) {
    canvas.save();
    canvas.translate(50, 50);
    canvas.rotate(angleDeg * math.pi / 180);
    canvas.translate(-50, -50);

    final outer = Rect.fromCenter(
      center: const Offset(50, 26),
      width: 30,
      height: 38,
    );
    canvas.drawOval(outer, Paint()..color = color);
    canvas.drawOval(outer, outline);

    final inner = Rect.fromCenter(
      center: const Offset(50, 24),
      width: 14,
      height: 20,
    );
    canvas.drawOval(
      inner,
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );
    canvas.restore();
  }

  void _paintFace(Canvas canvas) {
    final inkFill = Paint()..color = ink;
    final inkStroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final highlight = Paint()..color = highlightColor;
    final blushPaint = Paint()..color = blushColor.withValues(alpha: 0.75);
    final blinkScaleY = (1.0 - blinkProgress).clamp(0.12, 1.0);

    void drawBlush() {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(32, 62), width: 11, height: 7.2),
        blushPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(68, 62), width: 11, height: 7.2),
        blushPaint,
      );
    }

    void drawWavyMouth({double strokeWidth = 2.4}) {
      final mouth = Path()
        ..moveTo(45, 61)
        ..relativeQuadraticBezierTo(2.5, 6, 5, 0)
        ..relativeQuadraticBezierTo(2.5, 6, 5, 0)
        ..close();
      canvas.drawPath(mouth, Paint()..color = petalPrimary);
      canvas.drawPath(
        mouth,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    void drawClosedEyes({double y = 52}) {
      for (final cx in [36.0, 54.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(cx, y)
            ..quadraticBezierTo(cx + 5, y + 6, cx + 10, y),
          inkStroke,
        );
      }
    }

    switch (expression) {
      case MochiExpression.sad:
        drawClosedEyes();
        final tear = Path()
          ..moveTo(68, 56)
          ..quadraticBezierTo(65, 62, 68, 64)
          ..quadraticBezierTo(71, 62, 68, 56)
          ..close();
        canvas.drawPath(tear, Paint()..color = tearColor);
        canvas.drawPath(
          tear,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..strokeJoin = StrokeJoin.round,
        );
        canvas.drawPath(
          Path()
            ..moveTo(45, 66)
            ..quadraticBezierTo(50, 61, 55, 66),
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round,
        );
        drawBlush();
        return;
      case MochiExpression.sleepy:
        for (final cx in [36.0, 54.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(cx, 52.5)
              ..quadraticBezierTo(cx + 5, 55.5, cx + 10, 52.5),
            inkStroke..strokeWidth = 2.8,
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(47, 64)
            ..quadraticBezierTo(50, 66, 53, 64),
          inkStroke..strokeWidth = 2.4,
        );
        drawBlush();
        return;
      case MochiExpression.wow:
        for (final cx in [41.0, 59.0]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx, 52),
              width: 11.2,
              height: 14.8,
            ),
            inkFill,
          );
        }
        canvas.drawCircle(const Offset(43, 49.2), 2.4, highlight);
        canvas.drawCircle(const Offset(61, 49.2), 2.4, highlight);
        canvas.drawCircle(const Offset(39.2, 55.2), 1.2, highlight);
        canvas.drawCircle(const Offset(57.2, 55.2), 1.2, highlight);
        final mouth = Path()
          ..moveTo(50, 62.5)
          ..quadraticBezierTo(52.6, 67.5, 50, 67.5)
          ..quadraticBezierTo(47.4, 67.5, 50, 62.5)
          ..close();
        canvas.drawPath(mouth, Paint()..color = petalPrimary);
        canvas.drawPath(
          mouth,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..strokeJoin = StrokeJoin.round,
        );
        drawBlush();
        return;
      case MochiExpression.happy:
        for (final cx in [41.0, 59.0]) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(cx, 52), width: 10.4, height: 13.2),
            inkFill,
          );
        }
        canvas.drawCircle(const Offset(43, 49.6), 2.2, highlight);
        canvas.drawCircle(const Offset(61, 49.6), 2.2, highlight);
        canvas.drawCircle(const Offset(39.4, 55), 1.1, highlight);
        canvas.drawCircle(const Offset(57.4, 55), 1.1, highlight);
        drawWavyMouth();
        drawBlush();
        return;
      case MochiExpression.normal:
        final blinkingScale = blinkScaleY;
        if (blinkScaleY <= 0.35) {
          drawClosedEyes(y: 52);
        } else {
          for (final cx in [41.0, 59.0]) {
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(cx, 52),
                width: 10.4,
                height: 13.2 * blinkingScale,
              ),
              inkFill,
            );
          }
          if (blinkingScale > 0.6) {
            canvas.drawCircle(const Offset(43, 49.6), 2.2, highlight);
            canvas.drawCircle(const Offset(61, 49.6), 2.2, highlight);
            canvas.drawCircle(const Offset(39.4, 55), 1.1, highlight);
            canvas.drawCircle(const Offset(57.4, 55), 1.1, highlight);
          }
        }
        drawWavyMouth();
        drawBlush();
        return;
    }
  }

  @override
  bool shouldRepaint(covariant HanaChanPainter oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.petalPrimary != petalPrimary ||
      oldDelegate.petalSecondary != petalSecondary ||
      oldDelegate.faceColor != faceColor ||
      oldDelegate.blushColor != blushColor ||
      oldDelegate.bowColor != bowColor ||
      oldDelegate.tearColor != tearColor ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.expression != expression ||
      oldDelegate.blinkProgress != blinkProgress;
}

/// Maskot tema Samurai Kumo: Si Kabuto (helm kabuto berwajah gagah).
class SiKabutoPainter extends CustomPainter {
  final Color ink;
  final Color darkInk;
  final Color goldColor;
  final Color helmetColor;
  final Color guardColor;
  final Color faceColor;
  final Color visorColor;
  final Color cordColor;
  final Color shineColor;
  final MochiExpression expression;
  final double blinkProgress;

  const SiKabutoPainter({
    this.ink = const Color(0xFFF2EFE6),
    this.darkInk = const Color(0xFF0D0E11),
    this.goldColor = const Color(0xFFC9A24B),
    this.helmetColor = const Color(0xFF1E2025),
    this.guardColor = const Color(0xFF2A2D34),
    this.faceColor = const Color(0xFFF4F0E6),
    this.visorColor = const Color(0xFFE0243B),
    this.cordColor = const Color(0xFFE0243B),
    this.shineColor = Colors.white,
    this.expression = MochiExpression.normal,
    this.blinkProgress = 0.0,
  });

  factory SiKabutoPainter.fromTheme(
    PutarTheme theme, {
    MochiExpression expression = MochiExpression.normal,
    double blinkProgress = 0.0,
  }) {
    return SiKabutoPainter(
      ink: theme.ink,
      darkInk: theme.onLight ?? theme.mascotNose,
      goldColor: theme.secondary,
      helmetColor: theme.mascotFur,
      guardColor: theme.accentWarmSoft,
      faceColor: theme.mascotMuzzle,
      visorColor: theme.mascotEarPink,
      cordColor: theme.danger,
      shineColor: Colors.white,
      expression: expression,
      blinkProgress: blinkProgress,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    if (side <= 0) return;
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 100.0, side / 100.0);

    final darkStroke = Paint()
      ..color = darkInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final lightOutline = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final goldFill = Paint()..color = goldColor;
    final darkFill = Paint()..color = darkInk;

    // 1. Dua tanduk bulan sabit emas
    final leftHorn = Path()
      ..moveTo(44, 20)
      ..quadraticBezierTo(32, 0, 14, 4)
      ..quadraticBezierTo(30, 8, 38, 26)
      ..close();
    final rightHorn = Path()
      ..moveTo(56, 20)
      ..quadraticBezierTo(68, 0, 86, 4)
      ..quadraticBezierTo(70, 8, 62, 26)
      ..close();
    canvas.drawPath(leftHorn, goldFill);
    canvas.drawPath(leftHorn, darkStroke);
    canvas.drawPath(rightHorn, goldFill);
    canvas.drawPath(rightHorn, darkStroke);

    // 2. Penutup leher bertepi washi
    final leftGuard = Path()
      ..moveTo(14, 54)
      ..lineTo(2, 86)
      ..lineTo(28, 76)
      ..close();
    final rightGuard = Path()
      ..moveTo(86, 54)
      ..lineTo(98, 86)
      ..lineTo(72, 76)
      ..close();
    final guardFill = Paint()..color = guardColor;
    canvas.drawPath(leftGuard, guardFill);
    canvas.drawPath(leftGuard, lightOutline);
    canvas.drawPath(rightGuard, guardFill);
    canvas.drawPath(rightGuard, lightOutline);

    // 3. Wajah krem
    final faceRect = Rect.fromCenter(
      center: const Offset(50, 70),
      width: 48,
      height: 42,
    );
    canvas.drawOval(faceRect, Paint()..color = faceColor);
    canvas.drawOval(faceRect, darkStroke);

    // 4. Helm kabuto hitam bertepi putih
    final helmetPath = Path()
      ..moveTo(14, 56)
      ..quadraticBezierTo(14, 12, 50, 10)
      ..quadraticBezierTo(86, 12, 86, 56)
      ..quadraticBezierTo(50, 44, 14, 56)
      ..close();
    canvas.drawPath(helmetPath, Paint()..color = helmetColor);
    canvas.drawPath(
      helmetPath,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // 5. Pita merah pelindung mata
    final visorPath = Path()
      ..moveTo(18, 48)
      ..quadraticBezierTo(50, 36, 82, 48)
      ..lineTo(83, 56)
      ..quadraticBezierTo(50, 44, 17, 56)
      ..close();
    canvas.drawPath(visorPath, Paint()..color = visorColor);
    canvas.drawPath(visorPath, darkStroke);

    // 6. Rusuk emas + segitiga
    canvas.drawLine(
      const Offset(50, 12),
      const Offset(50, 34),
      Paint()
        ..color = goldColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(50, 22)
        ..lineTo(44, 30)
        ..lineTo(56, 30)
        ..close(),
      goldFill,
    );

    // 7. Wajah & tali dagu
    _paintFace(canvas, darkStroke: darkStroke, darkFill: darkFill);
    canvas.drawPath(
      Path()
        ..moveTo(28, 86)
        ..quadraticBezierTo(50, 98, 72, 86),
      Paint()
        ..color = cordColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  void _paintFace(
    Canvas canvas, {
    required Paint darkStroke,
    required Paint darkFill,
  }) {
    final shinePaint = Paint()..color = shineColor;
    final blinkScaleY = (1.0 - blinkProgress).clamp(0.12, 1.0);

    void drawAngryBrows() {
      final brows = Path()
        ..moveTo(35, 61)
        ..lineTo(45, 65)
        ..moveTo(65, 61)
        ..lineTo(55, 65);
      canvas.drawPath(
        brows,
        Paint()
          ..color = darkInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    switch (expression) {
      case MochiExpression.sad:
        final brows = Path()
          ..moveTo(36, 68)
          ..lineTo(44, 65)
          ..moveTo(64, 68)
          ..lineTo(56, 65);
        canvas.drawPath(
          brows,
          Paint()
            ..color = darkInk
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
        for (final cx in [38.0, 54.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(cx, 71)
              ..quadraticBezierTo(cx + 4, 74, cx + 8, 71),
            Paint()
              ..color = darkInk
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.0
              ..strokeCap = StrokeCap.round,
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(45, 79)
            ..quadraticBezierTo(50, 75, 55, 79),
          Paint()
            ..color = darkInk
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.8
            ..strokeCap = StrokeCap.round,
        );
        return;
      case MochiExpression.sleepy:
        drawAngryBrows();
        for (final cx in [38.0, 54.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(cx, 70)
              ..quadraticBezierTo(cx + 4, 73, cx + 8, 70),
            darkStroke..strokeWidth = 3.0,
          );
        }
        canvas.drawLine(
          const Offset(45, 78),
          const Offset(55, 78),
          darkStroke..strokeWidth = 3.0,
        );
        return;
      case MochiExpression.wow:
        drawAngryBrows();
        for (final cx in [41.0, 59.0]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx, 68),
              width: 8.4,
              height: 9.8,
            ),
            darkFill,
          );
          canvas.drawCircle(Offset(cx + 1.2, 66.6), 1.3, shinePaint);
        }
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(50, 78), width: 5.4, height: 6.0),
          darkFill,
        );
        return;
      case MochiExpression.happy:
        drawAngryBrows();
        for (final cx in [41.0, 59.0]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx, 68),
              width: 7.2,
              height: 8.4,
            ),
            darkFill,
          );
          canvas.drawCircle(Offset(cx + 1.2, 66.6), 1.2, shinePaint);
        }
        canvas.drawPath(
          Path()
            ..moveTo(44, 77)
            ..quadraticBezierTo(50, 80.5, 56, 77),
          darkStroke..strokeWidth = 3.0,
        );
        return;
      case MochiExpression.normal:
        drawAngryBrows();
        if (blinkScaleY <= 0.35) {
          for (final cx in [38.0, 54.0]) {
            canvas.drawPath(
              Path()
                ..moveTo(cx, 68)
                ..quadraticBezierTo(cx + 4, 71, cx + 8, 68),
              darkStroke..strokeWidth = 3.0,
            );
          }
        } else {
          for (final cx in [41.0, 59.0]) {
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(cx, 68),
                width: 7.2,
                height: 8.4 * blinkScaleY,
              ),
              darkFill,
            );
            if (blinkScaleY > 0.6) {
              canvas.drawCircle(
                Offset(cx + 1.2, 68 - 1.4 * blinkScaleY),
                1.2,
                shinePaint,
              );
            }
          }
        }
        canvas.drawLine(
          const Offset(44, 77),
          const Offset(56, 77),
          darkStroke..strokeWidth = 3.0,
        );
        return;
    }
  }

  @override
  bool shouldRepaint(covariant SiKabutoPainter oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.darkInk != darkInk ||
      oldDelegate.goldColor != goldColor ||
      oldDelegate.helmetColor != helmetColor ||
      oldDelegate.guardColor != guardColor ||
      oldDelegate.faceColor != faceColor ||
      oldDelegate.visorColor != visorColor ||
      oldDelegate.cordColor != cordColor ||
      oldDelegate.shineColor != shineColor ||
      oldDelegate.expression != expression ||
      oldDelegate.blinkProgress != blinkProgress;
}

/// Widget maskot seragam untuk seluruh tema yang memiliki maskot.
/// Untuk Mochi meneruskan ke [MochiWidget] demi kompatibilitas penuh; untuk
/// Bu Mangkok, Kepi, dan Koin Pixel memakai siklus kedip alami & bounce 200ms.
class ThemeMascotWidget extends StatefulWidget {
  final double size;
  final MochiExpression expression;
  final bool animate;
  final bool interactive;
  final bool excludeSemantics;
  final double? bellSwingRadians;
  final VoidCallback? onTap;

  const ThemeMascotWidget({
    super.key,
    this.size = 48,
    this.expression = MochiExpression.normal,
    this.animate = true,
    this.interactive = true,
    this.excludeSemantics = false,
    this.bellSwingRadians,
    this.onTap,
  });

  @override
  State<ThemeMascotWidget> createState() => _ThemeMascotWidgetState();
}

class _ThemeMascotWidgetState extends State<ThemeMascotWidget>
    with TickerProviderStateMixin {
  late final AnimationController _blinkController;
  late final AnimationController _bounceController;
  late final Animation<double> _bounceScale;
  Timer? _blinkTimer;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _bounceScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.08).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.08, end: 1.0).chain(
          CurveTween(curve: Curves.easeIn),
        ),
        weight: 50,
      ),
    ]).animate(_bounceController);

    _blinkTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !widget.animate) return;
      final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (reduceMotion) return;
      if (widget.expression != MochiExpression.normal) return;
      _blinkController.forward(from: 0).then((_) {
        if (mounted) _blinkController.reverse();
      });
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _blinkController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  void _handleTap(PutarTheme theme) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!reduceMotion) {
      _bounceController.forward(from: 0);
    }
    SoundService.instance.playMascotTap(theme);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PutarTheme.of(context);
    if (theme.mascot == null) {
      return SizedBox.square(dimension: widget.size);
    }

    if (theme.mascot == PutarMascotKind.mochi) {
      return MochiWidget(
        size: widget.size,
        expression: widget.expression,
        animate: widget.animate,
        enableTap: widget.interactive,
        decorative: widget.excludeSemantics,
        bellSwingRadians: widget.bellSwingRadians,
        onTap: widget.onTap,
      );
    }

    final painterBuilder = AnimatedBuilder(
      animation: Listenable.merge([_blinkController, _bounceScale]),
      builder: (context, _) {
        final painter = mascotPainterForTheme(
          theme,
          expression: widget.expression,
          blinkProgress: _blinkController.value,
        );
        return Transform.scale(
          scale: _bounceScale.value,
          child: SizedBox.square(
            dimension: widget.size,
            child: painter == null
                ? null
                : CustomPaint(painter: painter),
          ),
        );
      },
    );

    final interactiveWidget = widget.interactive
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _handleTap(theme),
            child: painterBuilder,
          )
        : painterBuilder;

    if (widget.excludeSemantics) {
      return ExcludeSemantics(child: interactiveWidget);
    }
    return Semantics(
      label: mascotSemanticLabel(theme),
      button: widget.interactive,
      child: interactiveWidget,
    );
  }
}

/// Tampilan maskot pahlawan pada layar hasil (Lolos / Lewat) untuk seluruh
/// tema bermaskot (`mochi`, `buMangkok`, `kepi`, `pixelCoin`).
class ThemeResultHero extends StatelessWidget {
  final bool isPassed;
  final double mascotSize;
  final Animation<double> progressAnimation;
  final Animation<double> scaleAnimation;
  final Animation<double> rotationAnimation;
  final Widget fallbackBadge;
  final bool disableAnimations;
  final double fallbackAngleRadians;

  const ThemeResultHero({
    super.key,
    required this.isPassed,
    required this.mascotSize,
    required this.progressAnimation,
    required this.scaleAnimation,
    required this.rotationAnimation,
    required this.fallbackBadge,
    this.disableAnimations = false,
    this.fallbackAngleRadians = -6.0 * math.pi / 180.0,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    final reduceMotion =
        disableAnimations || (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    if (t.mascot == null) {
      if (reduceMotion && disableAnimations) {
        return FadeTransition(
          opacity: progressAnimation,
          child: Transform.rotate(
            angle: fallbackAngleRadians,
            child: fallbackBadge,
          ),
        );
      }
      return AnimatedBuilder(
        animation: progressAnimation,
        builder: (context, child) {
          return Transform.rotate(
            angle: rotationAnimation.value,
            child: Transform.scale(
              scale: scaleAnimation.value,
              child: child,
            ),
          );
        },
        child: fallbackBadge,
      );
    }

    final expression = isPassed ? MochiExpression.happy : MochiExpression.sad;

    if (t.mascot == PutarMascotKind.pixelCoin) {
      final coinSize = mascotSize >= 150 ? 120.0 : 108.0;
      final coin = ThemeMascotWidget(
        size: coinSize,
        expression: expression,
        animate: !reduceMotion,
      );
      if (reduceMotion) return coin;
      return AnimatedBuilder(
        animation: progressAnimation,
        builder: (context, child) {
          final stepped =
              (progressAnimation.value * 6.0).floorToDouble() / 6.0;
          final coinScale = 0.4 + 0.6 * stepped;
          final coinDy = isPassed
              ? -12.0 * math.sin(stepped * math.pi).clamp(0.0, 1.0)
              : 0.0;
          return Transform.translate(
            offset: Offset(0, coinDy),
            child: Transform.scale(scale: coinScale, child: child),
          );
        },
        child: coin,
      );
    }

    Widget heroMascot = ThemeMascotWidget(
      size: mascotSize,
      expression: expression,
      animate: !reduceMotion,
    );

    if (t.mascot == PutarMascotKind.buMangkok) {
      final stamp = Transform.rotate(
        angle: -8.0 * math.pi / 180.0,
        child: Container(
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(t.chipRadius),
            border: Border.all(
              color: isPassed ? t.accentGreen : t.danger,
              width: 3.0,
            ),
            boxShadow: [
              BoxShadow(
                color: t.shadowColor,
                offset: t.miniShadowOffset,
                blurRadius: 0,
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                (t.chipRadius - 2).clamp(2.0, 99.0),
              ),
              border: Border.all(
                color: isPassed ? t.accentGreen : t.danger,
                width: 1.5,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                t.text(
                  isPassed
                      ? PutarCopyKeys.resultStampPass
                      : PutarCopyKeys.resultStampFail,
                ),
                maxLines: 1,
                style: t.chipLabel.copyWith(
                  color: isPassed ? t.accentGreen : t.danger,
                  fontWeight: t.weightExtraBold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ),
      );

      heroMascot = Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            heroMascot,
            Positioned(
              bottom: -10,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: mascotSize + 40),
                child: stamp,
              ),
            ),
          ],
        ),
      );
    } else if (t.mascot == PutarMascotKind.siKendi ||
        t.mascot == PutarMascotKind.siCaping ||
        t.mascot == PutarMascotKind.siLentera ||
        t.mascot == PutarMascotKind.hanaChan ||
        t.mascot == PutarMascotKind.siKabuto) {
      final stamp = _buildNewThemeResultStamp(t, isPassed);
      heroMascot = Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            heroMascot,
            Positioned(
              bottom: -10,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: mascotSize + 90),
                child: stamp,
              ),
            ),
          ],
        ),
      );
    } else if (t.mascot == PutarMascotKind.kepi && isPassed) {
      final starSize = mascotSize >= 150 ? 46.0 : 40.0;
      heroMascot = Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(right: starSize * 0.45),
            child: heroMascot,
          ),
          Positioned(
            top: 4,
            right: 0,
            child: CustomPaint(
              size: Size.square(starSize),
              painter: HappyStarfishPainter.fromTheme(t),
            ),
          ),
        ],
      );
    }

    if (reduceMotion) {
      if (disableAnimations) {
        return FadeTransition(opacity: progressAnimation, child: heroMascot);
      }
      return heroMascot;
    }

    final jumpHeight = mascotSize >= 150 ? 14.0 : 12.0;
    return AnimatedBuilder(
      animation: progressAnimation,
      builder: (context, child) {
        final jumpDy = isPassed
            ? -jumpHeight *
                math.sin(progressAnimation.value * math.pi).clamp(0.0, 1.0)
            : 0.0;
        return Transform.translate(
          offset: Offset(0, jumpDy),
          child: Transform.scale(
            scale: scaleAnimation.value,
            child: child,
          ),
        );
      },
      child: heroMascot,
    );
  }

  static Widget _buildNewThemeResultStamp(PutarTheme t, bool isPassed) {
    final label = t.text(
      isPassed
          ? PutarCopyKeys.resultStampPass
          : PutarCopyKeys.resultStampFail,
    );
    switch (t.mascot!) {
      case PutarMascotKind.siKendi:
        return Transform.rotate(
          angle: -6.0 * math.pi / 180.0,
          child: Container(
            padding: const EdgeInsets.all(1.4),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: t.primary, width: 1.4),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: t.primary, width: 1.4),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: t.fontFamily,
                    color: t.primary,
                    fontWeight: t.weightBold,
                    fontSize: 34,
                    height: 1.15,
                    letterSpacing: 34 * 0.14,
                  ),
                ),
              ),
            ),
          ),
        );

      case PutarMascotKind.siCaping:
        return Transform.rotate(
          angle: -6.0 * math.pi / 180.0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: t.primary, width: 4),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: t.fontFamily,
                  color: t.primary,
                  fontWeight: t.weightBold,
                  fontSize: 34,
                  height: 1.15,
                  letterSpacing: 34 * 0.10,
                ),
              ),
            ),
          ),
        );

      case PutarMascotKind.siLentera:
        return Transform.rotate(
          angle: -6.0 * math.pi / 180.0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: t.ink, width: 2),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: t.fontFamily,
                  color: t.ink,
                  fontWeight: t.weightBold,
                  fontSize: 22,
                  height: 1.25,
                  letterSpacing: 22 * 0.30,
                ),
              ),
            ),
          ),
        );

      case PutarMascotKind.hanaChan:
        return Transform.rotate(
          angle: -5.0 * math.pi / 180.0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: t.primary, width: 4),
              boxShadow: [
                BoxShadow(
                  color: t.primary,
                  offset: const Offset(0, 5),
                  blurRadius: 0,
                ),
                BoxShadow(
                  color: t.primary.withValues(alpha: 0.35),
                  offset: const Offset(0, 10),
                  blurRadius: 16,
                ),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: t.fontFamily,
                  color: t.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 32,
                  height: 1.15,
                  letterSpacing: 32 * 0.04,
                ),
              ),
            ),
          ),
        );

      case PutarMascotKind.siKabuto:
        final parts = label.split(' ');
        final kanji = parts.isNotEmpty ? parts.first : label;
        final latin = parts.length > 1 ? parts.sublist(1).join(' ') : '';
        return Transform.rotate(
          angle: -5.0 * math.pi / 180.0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 2, 12, 2),
            decoration: BoxDecoration(
              color: t.danger,
              border: Border.all(color: t.ink, width: 3),
              boxShadow: [
                BoxShadow(
                  color: t.danger,
                  offset: const Offset(5, 5),
                  blurRadius: 0,
                ),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    kanji,
                    style: t.kanjiTextStyle(
                      fontSize: 40,
                      color: t.ink,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),
                  if (latin.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      latin,
                      style: TextStyle(
                        fontFamily: t.fontFamily,
                        color: t.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                        height: 1.0,
                        letterSpacing: 22 * 0.14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
