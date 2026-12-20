import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/putar_theme.dart';

/// Ikon Navigasi: Roda / Main (viewBox 24x24).
/// Mendukung kelima gaya tema:
/// - `pasarMalam`: roda dengan satu irisan terlepas
/// - `kucing`: lingkaran berkuping dengan hub
/// - `warungSenja`: mangkok beruap hangat
/// - `pantaiSantai`: bola pantai bergaris
/// - `arcadeRetro`: joystick pixel crisp
class WheelNavPainter extends CustomPainter {
  final Color color;
  final Color hubColor;
  final PutarIconStyle style;

  const WheelNavPainter({
    this.color = PutarTheme.kPasarMalamInk,
    this.hubColor = PutarTheme.kPasarMalamSurface,
    this.style = PutarIconStyle.pasarMalam,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24.0;
    canvas.save();
    canvas.scale(scale, scale);

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final hubPaint = Paint()
      ..color = hubColor
      ..style = PaintingStyle.fill;

    switch (style) {
      case PutarIconStyle.kucing:
        // Kuping & roda tema Kucing Manis:
        // path d="M4.5 9L5.5 2.5L10 5.5ZM19.5 9L18.5 2.5L14 5.5Z"
        final earsPath = Path()
          ..moveTo(4.5, 9)
          ..lineTo(5.5, 2.5)
          ..lineTo(10, 5.5)
          ..close()
          ..moveTo(19.5, 9)
          ..lineTo(18.5, 2.5)
          ..lineTo(14, 5.5)
          ..close();
        canvas.drawPath(earsPath, fillPaint);
        canvas.drawCircle(const Offset(12, 14), 8.5, fillPaint);
        canvas.drawCircle(const Offset(12, 14), 2.3, hubPaint);
        canvas.restore();
        return;

      case PutarIconStyle.warungSenja:
        // Mangkok beruap (SnBrand.dc.html):
        // M3 12h18a9 9 0 0 1-18 0Z + 3 garis uap
        final bowlPath = Path()
          ..moveTo(3, 12)
          ..lineTo(21, 12)
          ..arcTo(
            Rect.fromCircle(center: const Offset(12, 12), radius: 9),
            0,
            math.pi,
            false,
          )
          ..close();
        canvas.drawPath(bowlPath, fillPaint);

        final steamPaint = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        for (final x in const [8.0, 12.0, 16.0]) {
          final steam = Path()
            ..moveTo(x, 8)
            ..quadraticBezierTo(x + 1.5, 6, x, 4);
          canvas.drawPath(steam, steamPaint);
        }
        canvas.restore();
        return;

      case PutarIconStyle.pantaiSantai:
        // Bola pantai (PtBrand.dc.html):
        // circle cx=12 cy=12 r=9 + alur M12 3c-3 4-3 14 0 18 & M3.5 9c5 2 12 2 17 0
        canvas.drawCircle(const Offset(12, 12), 9.0, fillPaint);
        final seamPaint = Paint()
          ..color = hubColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round;
        final seamV = Path()
          ..moveTo(12, 3)
          ..cubicTo(9, 7, 9, 17, 12, 21);
        final seamH = Path()
          ..moveTo(3.5, 9)
          ..cubicTo(8.5, 11, 15.5, 11, 20.5, 9);
        canvas.drawPath(seamV, seamPaint);
        canvas.drawPath(seamH, seamPaint);
        canvas.restore();
        return;

      case PutarIconStyle.arcadeRetro:
        // Joystick pixel crisp (ArBrand.dc.html):
        canvas.drawRect(const Rect.fromLTWH(10, 3, 4, 4), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(11, 7, 2, 7), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(4, 14, 16, 3), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(3, 17, 18, 4), fillPaint);
        canvas.restore();
        return;

      case PutarIconStyle.batikSogan:
        // Kendi berpegang (BkBrand.dc.html):
        final kendiPath = Path()
          ..moveTo(9, 4)
          ..lineTo(15, 4)
          ..lineTo(15, 7)
          ..quadraticBezierTo(19, 8, 19, 12)
          ..lineTo(19, 17)
          ..quadraticBezierTo(19, 20, 16, 20)
          ..lineTo(8, 20)
          ..quadraticBezierTo(5, 20, 5, 17)
          ..lineTo(5, 12)
          ..quadraticBezierTo(5, 8, 9, 7)
          ..close();
        canvas.drawPath(kendiPath, fillPaint);
        final kendiHandle = Path()
          ..moveTo(19, 11)
          ..quadraticBezierTo(22, 11, 22, 8);
        canvas.drawPath(
          kendiHandle,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round,
        );
        canvas.restore();
        return;

      case PutarIconStyle.sawahTeduh:
        // Caping & batang padi (SwBrand.dc.html):
        final capingPath = Path()
          ..moveTo(2, 15)
          ..lineTo(12, 4)
          ..lineTo(22, 15)
          ..quadraticBezierTo(12, 19, 2, 15)
          ..close();
        canvas.drawPath(capingPath, fillPaint);
        final stemArc = Path()
          ..moveTo(8, 19)
          ..quadraticBezierTo(12, 22, 16, 19);
        canvas.drawPath(
          stemArc,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round,
        );
        canvas.restore();
        return;

      case PutarIconStyle.langitCandi:
        // Lentera bergantung (LcBrand.dc.html):
        final lanternCap = Path()
          ..moveTo(8, 3)
          ..lineTo(16, 3)
          ..lineTo(14.5, 6)
          ..lineTo(9.5, 6)
          ..close();
        canvas.drawPath(lanternCap, fillPaint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(6, 6, 12, 13),
            const Radius.circular(4),
          ),
          fillPaint,
        );
        final lanternBase = Path()
          ..moveTo(9, 19)
          ..lineTo(15, 19)
          ..lineTo(14, 21.5)
          ..lineTo(10, 21.5)
          ..close();
        canvas.drawPath(lanternBase, fillPaint);
        canvas.restore();
        return;

      case PutarIconStyle.sakuraPink:
        // Bunga lima kelopak (SkBrand.dc.html):
        for (final c in const [
          Offset(12, 6),
          Offset(17.2, 9.8),
          Offset(15.2, 16),
          Offset(8.8, 16),
          Offset(6.8, 9.8),
        ]) {
          canvas.drawCircle(c, 4.0, fillPaint);
        }
        canvas.drawCircle(const Offset(12, 12), 2.0, hubPaint);
        canvas.restore();
        return;

      case PutarIconStyle.samuraiKumo:
        // Gerbang torii (SmBrand.dc.html):
        canvas.drawRect(const Rect.fromLTWH(2, 6, 20, 2.5), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(4, 3, 16, 2), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(5, 9, 2.6, 12), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(16.4, 9, 2.6, 12), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(5, 12, 14, 2), fillPaint);
        canvas.restore();
        return;

      case PutarIconStyle.pasarMalam:
        // 1. Badan Roda: M12 12 L19.8 7.5 A9 9 0 1 1 12 3 Z
        final wheelPath = Path();
        wheelPath.moveTo(12, 12);
        wheelPath.lineTo(19.8, 7.5);
        wheelPath.arcTo(
          Rect.fromCircle(center: const Offset(12, 12), radius: 9),
          -30 * math.pi / 180,
          300 * math.pi / 180,
          false,
        );
        wheelPath.close();
        canvas.drawPath(wheelPath, fillPaint);

        // 2. Irisan terlepas: M12.75 10.7 V1.7 A9 9 0 0 1 20.55 6.2 Z
        final slicePath = Path();
        slicePath.moveTo(12.75, 10.7);
        slicePath.lineTo(12.75, 1.7);
        slicePath.arcTo(
          Rect.fromCircle(center: const Offset(12.75, 10.7), radius: 9),
          -90 * math.pi / 180,
          60 * math.pi / 180,
          false,
        );
        slicePath.close();
        canvas.drawPath(slicePath, fillPaint);

        // 3. Hub putih r2.2 di (12, 12)
        canvas.drawCircle(const Offset(12, 12), 2.2, hubPaint);
        canvas.restore();
        return;
    }
  }

  @override
  bool shouldRepaint(covariant WheelNavPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.hubColor != hubColor ||
      oldDelegate.style != style;
}

/// Ikon Navigasi: Catatan (viewBox 24x24).
/// Mendukung kelima gaya tema (`pasarMalam`, `kucing`, `warungSenja`, `pantaiSantai`, `arcadeRetro`).
class ReceiptNavPainter extends CustomPainter {
  final Color color;
  final Color cutoutColor;
  final PutarIconStyle style;

  const ReceiptNavPainter({
    this.color = PutarTheme.kPasarMalamInk,
    this.cutoutColor = PutarTheme.kPasarMalamSurface,
    this.style = PutarIconStyle.pasarMalam,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24.0;
    canvas.save();
    canvas.scale(scale, scale);

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final cutoutPaint = Paint()
      ..color = cutoutColor
      ..style = PaintingStyle.fill;

    switch (style) {
      case PutarIconStyle.kucing:
        // Struk berkuping tema Kucing Manis:
        // M5 4.5L6 .5L9.5 3ZM19 4.5L18 .5L14.5 3Z
        final earsPath = Path()
          ..moveTo(5, 4.5)
          ..lineTo(6, 0.5)
          ..lineTo(9.5, 3)
          ..close()
          ..moveTo(19, 4.5)
          ..lineTo(18, 0.5)
          ..lineTo(14.5, 3)
          ..close();
        canvas.drawPath(earsPath, fillPaint);

        final bodyPath = Path()
          ..moveTo(5, 4)
          ..lineTo(19, 4)
          ..lineTo(19, 21)
          ..lineTo(19 - 2.3, 21 - 1.6)
          ..lineTo(19 - 4.6, 21)
          ..lineTo(19 - 7.0, 21 - 1.6)
          ..lineTo(19 - 9.4, 21)
          ..lineTo(19 - 11.7, 21 - 1.6)
          ..lineTo(5, 21)
          ..close();
        canvas.drawPath(bodyPath, fillPaint);

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(8, 8, 8, 2),
            const Radius.circular(1),
          ),
          cutoutPaint,
        );
        canvas.drawCircle(const Offset(12, 14.5), 2.4, cutoutPaint);
        canvas.restore();
        return;

      case PutarIconStyle.warungSenja:
        // Nota warung bergaris (SnBrand.dc.html):
        final receiptPath = _buildSawtoothReceiptPath();
        canvas.drawPath(receiptPath, fillPaint);
        final lineStroke = Paint()
          ..color = cutoutColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(8, 8), const Offset(16, 8), lineStroke);
        canvas.drawLine(const Offset(8, 12), const Offset(16, 12), lineStroke);
        canvas.drawLine(const Offset(8, 16), const Offset(13, 16), lineStroke);
        canvas.restore();
        return;

      case PutarIconStyle.pantaiSantai:
        // Kerang pantai (PtBrand.dc.html):
        // M12 3c5 0 9 4 9 9 0 4-3 8-9 9-6-1-9-5-9-9 0-5 4-9 9-9Z
        final shellPath = Path()
          ..moveTo(12, 3)
          ..cubicTo(17, 3, 21, 7, 21, 12)
          ..cubicTo(21, 16, 18, 20, 12, 21)
          ..cubicTo(6, 20, 3, 16, 3, 12)
          ..cubicTo(3, 7, 7, 3, 12, 3)
          ..close();
        canvas.drawPath(shellPath, fillPaint);
        final ribPaint = Paint()
          ..color = cutoutColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(12, 6), const Offset(12, 19), ribPaint);
        canvas.drawLine(const Offset(7.5, 8), const Offset(11, 19), ribPaint);
        canvas.drawLine(const Offset(16.5, 8), const Offset(13, 19), ribPaint);
        canvas.restore();
        return;

      case PutarIconStyle.arcadeRetro:
        // Papan klip pixel crisp (ArBrand.dc.html):
        canvas.drawRect(const Rect.fromLTWH(5, 4, 14, 17), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(9, 2, 6, 4), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(8, 10, 8, 2), cutoutPaint);
        canvas.drawRect(const Rect.fromLTWH(8, 14, 8, 2), cutoutPaint);
        canvas.restore();
        return;

      case PutarIconStyle.batikSogan:
        // Kitab catatan (BkBrand.dc.html):
        final bookPath = Path()
          ..moveTo(5, 3)
          ..lineTo(17, 3)
          ..arcToPoint(
            const Offset(19, 5),
            radius: const Radius.circular(2),
          )
          ..lineTo(19, 21)
          ..lineTo(7, 21)
          ..arcToPoint(
            const Offset(5, 19),
            radius: const Radius.circular(2),
          )
          ..close();
        canvas.drawPath(bookPath, fillPaint);
        final bookLines = Paint()
          ..color = cutoutColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(9, 8), const Offset(15, 8), bookLines);
        canvas.drawLine(const Offset(9, 12), const Offset(15, 12), bookLines);
        canvas.drawLine(const Offset(9, 16), const Offset(13, 16), bookLines);
        canvas.restore();
        return;

      case PutarIconStyle.sawahTeduh:
        // Lumbung padi (SwBrand.dc.html):
        final barnPath = Path()
          ..moveTo(3, 11)
          ..lineTo(12, 4)
          ..lineTo(21, 11)
          ..lineTo(21, 21)
          ..lineTo(3, 21)
          ..close();
        canvas.drawPath(barnPath, fillPaint);
        canvas.drawRect(
          const Rect.fromLTWH(9, 13, 6, 8),
          cutoutPaint,
        );
        canvas.restore();
        return;

      case PutarIconStyle.langitCandi:
        // Lontar (LcBrand.dc.html):
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 6, 18, 12),
            const Radius.circular(2),
          ),
          fillPaint,
        );
        final lontarLines = Paint()
          ..color = cutoutColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(6, 10), const Offset(18, 10), lontarLines);
        canvas.drawLine(const Offset(6, 14), const Offset(18, 14), lontarLines);
        canvas.restore();
        return;

      case PutarIconStyle.sakuraPink:
        // Amplop cinta (SkBrand.dc.html):
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 6, 18, 13),
            const Radius.circular(2),
          ),
          fillPaint,
        );
        final flapPath = Path()
          ..moveTo(3, 8)
          ..lineTo(12, 14)
          ..lineTo(21, 8);
        canvas.drawPath(
          flapPath,
          Paint()
            ..color = cutoutColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        canvas.restore();
        return;

      case PutarIconStyle.samuraiKumo:
        // Gulungan washi (SmBrand.dc.html):
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 4, 18, 3),
            const Radius.circular(1.5),
          ),
          fillPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 17, 18, 3),
            const Radius.circular(1.5),
          ),
          fillPaint,
        );
        canvas.drawRect(const Rect.fromLTWH(5, 7, 14, 10), fillPaint);
        final scrollLines = Paint()
          ..color = cutoutColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        canvas.drawLine(const Offset(8, 10), const Offset(16, 10), scrollLines);
        canvas.drawLine(const Offset(8, 13), const Offset(16, 13), scrollLines);
        canvas.restore();
        return;

      case PutarIconStyle.pasarMalam:
        final receiptPath = _buildSawtoothReceiptPath();
        canvas.drawPath(receiptPath, fillPaint);

        // Garis struk: rect x=8, y=6.5, w=8, h=2, rx=1
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(8, 6.5, 8, 2),
            const Radius.circular(1),
          ),
          cutoutPaint,
        );

        // Koin berlubang: circle cx=12, cy=13.5, r=2.6
        canvas.drawCircle(const Offset(12, 13.5), 2.6, cutoutPaint);
        canvas.restore();
        return;
    }
  }

  Path _buildSawtoothReceiptPath() {
    return Path()
      ..moveTo(5, 2.5)
      ..lineTo(19, 2.5)
      ..lineTo(19, 21.0)
      ..lineTo(19 - 2.3, 21.0 - 1.6)
      ..lineTo(19 - 2.3 - 2.3, 21.0)
      ..lineTo(19 - 4.6 - 2.4, 21.0 - 1.6)
      ..lineTo(19 - 7.0 - 2.4, 21.0)
      ..lineTo(19 - 9.4 - 2.3, 21.0 - 1.6)
      ..lineTo(5, 21.0)
      ..close();
  }

  @override
  bool shouldRepaint(covariant ReceiptNavPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.cutoutColor != cutoutColor ||
      oldDelegate.style != style;
}

/// Ikon Navigasi: Riwayat (viewBox 24x24).
/// Mendukung kelima gaya tema (`pasarMalam`, `kucing`, `warungSenja`, `pantaiSantai`, `arcadeRetro`).
class HistoryNavPainter extends CustomPainter {
  final Color color;
  final Color cutoutColor;
  final PutarIconStyle style;

  const HistoryNavPainter({
    this.color = PutarTheme.kPasarMalamInk,
    this.cutoutColor = PutarTheme.kPasarMalamSurface,
    this.style = PutarIconStyle.pasarMalam,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24.0;
    canvas.save();
    canvas.scale(scale, scale);

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (style) {
      case PutarIconStyle.warungSenja:
        // Tumpukan koin (SnBrand.dc.html):
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(12, 6), width: 14, height: 6),
          fillPaint,
        );
        canvas.drawPath(_buildCoinBandPath(topY: 6), fillPaint);
        canvas.drawPath(_buildCoinBandPath(topY: 12), fillPaint);
        canvas.restore();
        return;

      case PutarIconStyle.pantaiSantai:
        // Gelombang ombak (PtBrand.dc.html):
        // M2 16q3-7 6-2.5t6-1.5 4-5 4 3V21H2Z
        final wavePath = Path()
          ..moveTo(2, 16)
          ..quadraticBezierTo(5, 9, 8, 13.5)
          ..quadraticBezierTo(11, 18, 14, 12)
          ..quadraticBezierTo(17, 6, 18, 7)
          ..quadraticBezierTo(19, 8, 22, 10)
          ..lineTo(22, 21)
          ..lineTo(2, 21)
          ..close();
        canvas.drawPath(wavePath, fillPaint);
        canvas.restore();
        return;

      case PutarIconStyle.arcadeRetro:
        // Piala pixel crisp (ArBrand.dc.html):
        canvas.drawRect(const Rect.fromLTWH(7, 3, 10, 8), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(3, 4, 4, 4), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(17, 4, 4, 4), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(10, 11, 4, 5), fillPaint);
        canvas.drawRect(const Rect.fromLTWH(7, 16, 10, 3), fillPaint);
        canvas.restore();
        return;

      case PutarIconStyle.batikSogan:
        // Motif kawung empat bulatan (BkBrand.dc.html):
        for (final c in const [
          Offset(8, 12),
          Offset(16, 12),
          Offset(12, 7.5),
          Offset(12, 16.5),
        ]) {
          canvas.drawCircle(c, 4.5, fillPaint);
        }
        canvas.drawCircle(
          const Offset(12, 12),
          2.0,
          Paint()..color = cutoutColor,
        );
        canvas.restore();
        return;

      case PutarIconStyle.sawahTeduh:
        // Batang padi (SwBrand.dc.html):
        final riceStroke = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(12, 21), const Offset(12, 8), riceStroke);
        final riceBranches = Path()
          ..moveTo(12, 12)
          ..quadraticBezierTo(8, 11, 7, 7)
          ..moveTo(12, 12)
          ..quadraticBezierTo(16, 11, 17, 7)
          ..moveTo(12, 17)
          ..quadraticBezierTo(8, 16, 7, 12)
          ..moveTo(12, 17)
          ..quadraticBezierTo(16, 16, 17, 12);
        canvas.drawPath(riceBranches, riceStroke);
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(12, 5),
            width: 4,
            height: 6.4,
          ),
          fillPaint,
        );
        canvas.restore();
        return;

      case PutarIconStyle.langitCandi:
        // Bulan sabit & bintang (LcBrand.dc.html):
        final moonPath = Path()
          ..moveTo(20, 14)
          ..arcToPoint(
            const Offset(10, 4),
            radius: const Radius.circular(8),
            largeArc: true,
            clockwise: true,
          )
          ..arcToPoint(
            const Offset(20, 14),
            radius: const Radius.circular(6.5),
            clockwise: false,
          )
          ..close();
        canvas.drawPath(moonPath, fillPaint);
        final starPath = Path()
          ..moveTo(18, 3)
          ..lineTo(18.8, 5)
          ..lineTo(20.8, 5.8)
          ..lineTo(18.8, 6.6)
          ..lineTo(18, 8.6)
          ..lineTo(17.2, 6.6)
          ..lineTo(15.2, 5.8)
          ..lineTo(17.2, 5)
          ..close();
        canvas.drawPath(starPath, fillPaint);
        canvas.restore();
        return;

      case PutarIconStyle.sakuraPink:
        // Tiga dango (SkBrand.dc.html):
        for (final c in const [
          Offset(12, 5.5),
          Offset(12, 12),
          Offset(12, 18.5),
        ]) {
          canvas.drawCircle(c, 3.6, fillPaint);
        }
        canvas.restore();
        return;

      case PutarIconStyle.samuraiKumo:
        // Awan kumo (SmBrand.dc.html):
        final cloudPath = Path()
          ..moveTo(7, 18)
          ..arcToPoint(
            const Offset(6.5, 10),
            radius: const Radius.circular(4),
            clockwise: true,
          )
          ..arcToPoint(
            const Offset(17, 8.5),
            radius: const Radius.circular(5.5),
            clockwise: true,
          )
          ..arcToPoint(
            const Offset(17.5, 18),
            radius: const Radius.circular(4.5),
            clockwise: true,
          )
          ..close();
        canvas.drawPath(cloudPath, fillPaint);
        canvas.restore();
        return;

      case PutarIconStyle.pasarMalam:
      case PutarIconStyle.kucing:
        // Tiga batang membulat:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3.5, 13, 4.5, 8),
            const Radius.circular(2.2),
          ),
          fillPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(9.8, 8.5, 4.5, 12.5),
            const Radius.circular(2.2),
          ),
          fillPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(16, 3, 4.5, 18),
            const Radius.circular(2.2),
          ),
          fillPaint,
        );
        canvas.restore();
        return;
    }
  }

  Path _buildCoinBandPath({required double topY}) {
    final bottomY = topY + 4.0;
    return Path()
      ..moveTo(5, topY)
      ..lineTo(5, bottomY)
      ..cubicTo(5, bottomY + 1.7, 8.1, bottomY + 3.0, 12, bottomY + 3.0)
      ..cubicTo(15.9, bottomY + 3.0, 19, bottomY + 1.7, 19, bottomY)
      ..lineTo(19, topY)
      ..cubicTo(19, topY + 1.7, 15.9, topY + 3.0, 12, topY + 3.0)
      ..cubicTo(8.1, topY + 3.0, 5, topY + 1.7, 5, topY)
      ..close();
  }

  @override
  bool shouldRepaint(covariant HistoryNavPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.cutoutColor != cutoutColor ||
      oldDelegate.style != style;
}
