import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../theme/putar_theme.dart';

/// Tinggi dekorasi atas layar (di luar status bar sistem).
double screenDecorHeight(PutarScreenDecor decor) {
  switch (decor) {
    case PutarScreenDecor.none:
      return 0.0;
    case PutarScreenDecor.awning:
      return 22.0;
    case PutarScreenDecor.wave:
      return 12.0;
    case PutarScreenDecor.arcadeHud:
      return 19.0;
    case PutarScreenDecor.kawungRibbon:
      return 22.0;
    case PutarScreenDecor.sawahHills:
      return 26.0;
    case PutarScreenDecor.stupaStars:
      return 26.0;
    case PutarScreenDecor.sakuraBranch:
      return 30.0;
    case PutarScreenDecor.kumoBanner:
      return 26.0;
  }
}

/// Pola latar belakang layar sesuai `theme.backgroundPattern`.
class PutarBackgroundLayer extends StatelessWidget {
  final PutarTheme theme;
  final Color? baseColorOverride;

  const PutarBackgroundLayer({
    super.key,
    required this.theme,
    this.baseColorOverride,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = baseColorOverride ?? theme.bg;
    final hasCustomBg = baseColorOverride != null && baseColorOverride != theme.bg;

    switch (theme.backgroundPattern) {
      case PutarBackgroundPattern.solid:
        return ColoredBox(color: baseColor);

      case PutarBackgroundPattern.beachGradient:
        if (hasCustomBg ||
            theme.bgGradientMid == null ||
            theme.bgGradientEnd == null) {
          return ColoredBox(color: baseColor);
        }
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.55, 1.0],
              colors: [
                theme.bg,
                theme.bgGradientMid!,
                theme.bgGradientEnd!,
              ],
            ),
          ),
        );

      case PutarBackgroundPattern.batik:
        return CustomPaint(
          painter: _BatikPatternPainter(
            baseColor: baseColor,
            dotPrimary: theme.accentCoral,
            dotSecondary: theme.accentOrange,
          ),
          child: const SizedBox.expand(),
        );

      case PutarBackgroundPattern.arcadeGridScan:
        return CustomPaint(
          painter: _ArcadeGridPainter(
            baseColor: baseColor,
            gridColor: theme.ink,
          ),
          child: const SizedBox.expand(),
        );

      case PutarBackgroundPattern.kawungDots:
        return CustomPaint(
          painter: _KawungDotsPainter(
            baseColor: baseColor,
            dotDark: theme.textSecondary,
            dotGold: theme.accentOrange,
          ),
          child: const SizedBox.expand(),
        );

      case PutarBackgroundPattern.sawahMist:
        if (hasCustomBg ||
            theme.bgGradientEnd == null ||
            theme.bgGradientEnd == theme.bg) {
          return ColoredBox(color: baseColor);
        }
        if (theme.bgGradientMid != null) {
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.7, 1.0],
                colors: [
                  theme.bg,
                  theme.bgGradientMid!,
                  theme.bgGradientEnd!,
                ],
              ),
            ),
          );
        }
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [theme.bg, theme.bgGradientEnd!],
            ),
          ),
        );

      case PutarBackgroundPattern.candiTwilight:
        if (hasCustomBg ||
            theme.bgGradientEnd == null ||
            theme.bgGradientEnd == theme.bg) {
          return ColoredBox(color: baseColor);
        }
        return CustomPaint(
          painter: _CandiTwilightPainter(
            startColor: theme.bg,
            endColor: theme.bgGradientEnd!,
            starColor: theme.secondary,
          ),
          child: const SizedBox.expand(),
        );

      case PutarBackgroundPattern.sakuraFloat:
        if (hasCustomBg) {
          return ColoredBox(color: baseColor);
        }
        return _SakuraFloatBackground(theme: theme);

      case PutarBackgroundPattern.samuraiSumi:
        if (hasCustomBg) {
          return ColoredBox(color: baseColor);
        }
        return CustomPaint(
          painter: _SamuraiSumiPainter(theme: theme),
          child: const SizedBox.expand(),
        );
    }
  }
}

/// Pola titik kawung Batik Sogan (30px tile, 2 radial dot).
class _KawungDotsPainter extends CustomPainter {
  final Color baseColor;
  final Color dotDark;
  final Color dotGold;

  const _KawungDotsPainter({
    required this.baseColor,
    required this.dotDark,
    required this.dotGold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = baseColor);
    const tile = 30.0;
    final darkPaint = Paint()..color = dotDark.withValues(alpha: 0.10);
    final goldPaint = Paint()..color = dotGold.withValues(alpha: 0.10);
    final cols = (size.width / tile).ceil() + 2;
    final rows = (size.height / tile).ceil() + 2;
    for (int row = -1; row < rows; row++) {
      final y = row * tile;
      for (int col = -1; col < cols; col++) {
        final x = col * tile;
        canvas.drawCircle(Offset(x, y), 5.0, goldPaint);
        canvas.drawCircle(Offset(x + 15.0, y + 15.0), 5.0, darkPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _KawungDotsPainter oldDelegate) =>
      oldDelegate.baseColor != baseColor ||
      oldDelegate.dotDark != dotDark ||
      oldDelegate.dotGold != dotGold;
}

/// Latar Langit Candi: gradien senja lembut + dua lapis bintang emas.
class _CandiTwilightPainter extends CustomPainter {
  final Color startColor;
  final Color endColor;
  final Color starColor;

  const _CandiTwilightPainter({
    required this.startColor,
    required this.endColor,
    required this.starColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [startColor, endColor],
        ).createShader(Offset.zero & size),
    );
    final starStrong = Paint()..color = starColor.withValues(alpha: 0.35);
    final starSoft = Paint()..color = starColor.withValues(alpha: 0.30);
    const tileA = 90.0;
    final colsA = (size.width / tileA).ceil() + 1;
    final rowsA = (size.height / tileA).ceil() + 1;
    for (int r = 0; r <= rowsA; r++) {
      for (int c = 0; c <= colsA; c++) {
        canvas.drawCircle(
          Offset(c * tileA + tileA * 0.20, r * tileA + tileA * 0.15),
          1.5,
          starStrong,
        );
      }
    }
    const tileB = 130.0;
    final colsB = (size.width / tileB).ceil() + 1;
    final rowsB = (size.height / tileB).ceil() + 1;
    for (int r = 0; r <= rowsB; r++) {
      for (int c = 0; c <= colsB; c++) {
        canvas.drawCircle(
          Offset(
            c * tileB + tileB * 0.70,
            r * tileB + tileB * 0.40,
          ),
          1.5,
          starSoft,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CandiTwilightPainter oldDelegate) =>
      oldDelegate.startColor != startColor ||
      oldDelegate.endColor != endColor ||
      oldDelegate.starColor != starColor;
}

/// Latar Samurai Kumo: sumi gelap + pola seigaiha halus + matahari merah samar.
class _SamuraiSumiPainter extends CustomPainter {
  final PutarTheme theme;

  const _SamuraiSumiPainter({required this.theme});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = theme.bg);

    // Seigaiha repeating radial (32x16 tile, ring 2px tiap 8px).
    final ringPaint = Paint()
      ..color = theme.ink.withValues(alpha: 0.045)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    const tileW = 32.0;
    const tileH = 16.0;
    final cols = (size.width / tileW).ceil() + 1;
    final rows = (size.height / tileH).ceil() + 1;
    for (int row = -1; row < rows; row++) {
      for (int col = -1; col < cols; col++) {
        final center = Offset(col * tileW + tileW / 2, row * tileH + tileH);
        canvas.save();
        canvas.clipRect(
          Rect.fromLTWH(col * tileW, row * tileH, tileW, tileH),
        );
        canvas.drawCircle(center, 1.0, ringPaint);
        canvas.drawCircle(center, 9.0, ringPaint);
        canvas.drawCircle(center, 17.0, ringPaint);
        canvas.restore();
      }
    }

    // Matahari merah samar di kiri atas.
    canvas.drawCircle(
      const Offset(40, 170),
      100.0,
      Paint()..color = theme.danger.withValues(alpha: 0.14),
    );
  }

  @override
  bool shouldRepaint(covariant _SamuraiSumiPainter oldDelegate) =>
      oldDelegate.theme.id != theme.id;
}

/// Latar Sakura Pink: gradien pink + dot + kelopak melayang + kelip bintang.
class _SakuraFloatBackground extends StatefulWidget {
  final PutarTheme theme;

  const _SakuraFloatBackground({required this.theme});

  @override
  State<_SakuraFloatBackground> createState() => _SakuraFloatBackgroundState();
}

class _SakuraFloatBackgroundState extends State<_SakuraFloatBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1680),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _controller.stop();
      _controller.value = 0.35;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _SakuraFloatPainter(
                  theme: widget.theme,
                  elapsedSeconds: _controller.value * 1680.0,
                  staticFrame: reduceMotion,
                ),
                child: const SizedBox.expand(),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SakuraFloatPainter extends CustomPainter {
  final PutarTheme theme;
  final double elapsedSeconds;
  final bool staticFrame;

  const _SakuraFloatPainter({
    required this.theme,
    required this.elapsedSeconds,
    required this.staticFrame,
  });

  static const _petals = <List<double>>[
    // x, size, duration(s), delay(s), baseRotation(deg), colorIndex
    [20, 14, 10, 0.0, 0, 0],
    [90, 18, 12, 1.3, 40, 1],
    [160, 22, 14, 2.6, 80, 0],
    [230, 14, 16, 3.9, 120, 1],
    [300, 18, 10, 5.2, 160, 0],
    [350, 22, 12, 6.5, 200, 1],
    [60, 14, 14, 7.8, 240, 0],
    [200, 18, 16, 9.1, 280, 1],
  ];

  static const _twinkles = <List<double>>[
    // x, y, size, duration(s), delay(s), colorIndex
    [30, 120, 10, 2, 0.0, 0],
    [340, 200, 13, 3, 0.5, 1],
    [300, 360, 16, 4, 1.0, 0],
    [40, 520, 10, 2, 1.5, 1],
    [350, 600, 13, 3, 2.0, 0],
    [180, 700, 16, 4, 2.5, 1],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Gradient pink lembut.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.bg,
            theme.bgGradientEnd ?? theme.bg,
          ],
        ).createShader(Offset.zero & size),
    );

    // Dua lapis dot pink.
    final strongDot = Paint()
      ..color = const Color(0xFFFF6FA0).withValues(alpha: 0.16);
    final softDot = Paint()
      ..color = const Color(0xFFFF6FA0).withValues(alpha: 0.10);
    const tileA = 72.0;
    for (int r = 0; r * tileA <= size.height; r++) {
      for (int c = 0; c * tileA <= size.width; c++) {
        canvas.drawCircle(
          Offset(c * tileA + 18, r * tileA + 18),
          3.0,
          strongDot,
        );
      }
    }
    const tileB = 90.0;
    for (int r = 0; r * tileB <= size.height; r++) {
      for (int c = 0; c * tileB <= size.width; c++) {
        canvas.drawCircle(
          Offset(c * tileB + 54, r * tileB + 50),
          2.5,
          softDot,
        );
      }
    }

    // Kelopak melayang (8).
    final petalPath = Path()
      ..moveTo(10, 19)
      ..cubicTo(3, 14, 2, 6, 7, 2)
      ..quadraticBezierTo(10, 4, 13, 2)
      ..cubicTo(18, 6, 17, 14, 10, 19)
      ..close();
    final petalColors = <Color>[
      const Color(0xFFFFB3CC),
      const Color(0xFFFF79A7),
    ];
    for (final spec in _petals) {
      final x = spec[0];
      final petalSize = spec[1];
      final duration = spec[2];
      final delay = spec[3];
      final baseRot = spec[4] * math.pi / 180.0;
      final color = petalColors[spec[5].toInt()];
      final progress = ((elapsedSeconds + delay) % duration) / duration;
      final tx = x - 60.0 * progress;
      final ty = -24.0 + 880.0 * progress;
      final rotation = baseRot + 300.0 * math.pi / 180.0 * progress;
      final opacity = progress < 0.10
          ? (progress / 0.10) * 0.8
          : 0.8 * (1.0 - (progress - 0.10) / 0.90);
      final scale = petalSize / 20.0;
      canvas.save();
      canvas.translate(tx + petalSize / 2, ty + petalSize / 2);
      canvas.rotate(rotation);
      canvas.scale(scale, scale);
      canvas.translate(-10, -10);
      canvas.drawPath(
        petalPath,
        Paint()..color = color.withValues(alpha: opacity.clamp(0.0, 0.8)),
      );
      canvas.restore();
    }

    // Enam kilau bintang (twinkle).
    final starPath = Path()
      ..moveTo(10, 0)
      ..lineTo(12.4, 7.6)
      ..lineTo(20, 10)
      ..lineTo(12.4, 12.4)
      ..lineTo(10, 20)
      ..lineTo(7.6, 12.4)
      ..lineTo(0, 10)
      ..lineTo(7.6, 7.6)
      ..close();
    final twinkleColors = <Color>[
      const Color(0xFFFFE27A),
      const Color(0xFFFFFFFF),
    ];
    for (final spec in _twinkles) {
      final x = spec[0];
      final y = spec[1];
      final starSize = spec[2];
      final duration = spec[3];
      final delay = spec[4];
      final color = twinkleColors[spec[5].toInt()];
      final phase = ((elapsedSeconds + delay) % duration) / duration;
      final wave = (1.0 - math.cos(phase * 2 * math.pi)) / 2;
      final scale = 0.5 + 0.65 * wave;
      final opacity = 0.4 + 0.6 * wave;
      canvas.save();
      canvas.translate(x + starSize / 2, y + starSize / 2);
      canvas.scale(starSize / 20.0 * scale, starSize / 20.0 * scale);
      canvas.translate(-10, -10);
      canvas.drawPath(
        starPath,
        Paint()..color = color.withValues(alpha: opacity.clamp(0.4, 1.0)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SakuraFloatPainter oldDelegate) =>
      oldDelegate.theme.id != theme.id ||
      oldDelegate.elapsedSeconds != elapsedSeconds ||
      oldDelegate.staticFrame != staticFrame;
}

class _BatikPatternPainter extends CustomPainter {
  final Color baseColor;
  final Color dotPrimary;
  final Color dotSecondary;

  const _BatikPatternPainter({
    required this.baseColor,
    required this.dotPrimary,
    required this.dotSecondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = baseColor,
    );

    const tileSize = 28.0;
    final p1 = Paint()
      ..color = dotPrimary.withValues(alpha: 0.09)
      ..style = PaintingStyle.fill;
    final p2 = Paint()
      ..color = dotSecondary.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    final cols = (size.width / tileSize).ceil() + 1;
    final rows = (size.height / tileSize).ceil() + 1;

    for (int row = 0; row < rows; row++) {
      final y = row * tileSize;
      for (int col = 0; col < cols; col++) {
        final x = col * tileSize;
        canvas.drawCircle(Offset(x, y), 6.0, p2);
        canvas.drawCircle(Offset(x + 14.0, y + 14.0), 4.0, p1);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BatikPatternPainter oldDelegate) =>
      oldDelegate.baseColor != baseColor ||
      oldDelegate.dotPrimary != dotPrimary ||
      oldDelegate.dotSecondary != dotSecondary;
}

class _ArcadeGridPainter extends CustomPainter {
  final Color baseColor;
  final Color gridColor;

  const _ArcadeGridPainter({
    required this.baseColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = baseColor,
    );

    const step = 20.0;
    final linePaint = Paint()
      ..color = gridColor.withValues(alpha: 0.07)
      ..strokeWidth = 1.0;

    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArcadeGridPainter oldDelegate) =>
      oldDelegate.baseColor != baseColor || oldDelegate.gridColor != gridColor;
}

/// Overlay scanline CRT 4dp (non-interaktif) ketika `theme.scanlineOpacity > 0`.
class PutarScanlineOverlay extends StatelessWidget {
  final PutarTheme theme;

  const PutarScanlineOverlay({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    if (theme.scanlineOpacity <= 0) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _ScanlinePainter(opacity: theme.scanlineOpacity),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  final double opacity;

  const _ScanlinePainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final stripePaint = Paint()
      ..color = Colors.black.withValues(alpha: opacity.clamp(0.0, 0.3))
      ..style = PaintingStyle.fill;
    for (double y = 0; y < size.height; y += 4.0) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 2.0), stripePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}

/// Hiasan atas layar non-interaktif (`awning`, `wave`, `arcadeHud`).
class PutarScreenDecorOverlay extends StatelessWidget {
  final PutarTheme theme;

  const PutarScreenDecorOverlay({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    switch (theme.screenDecor) {
      case PutarScreenDecor.none:
        return const SizedBox.shrink();

      case PutarScreenDecor.awning:
        return IgnorePointer(
          child: ExcludeSemantics(
            child: SizedBox(
              height: 22,
              width: double.infinity,
              child: CustomPaint(
                painter: _AwningPainter(
                  stripePrimary: theme.primary,
                  stripeCream: theme.surface,
                  borderColor: theme.ink,
                ),
              ),
            ),
          ),
        );

      case PutarScreenDecor.wave:
        return IgnorePointer(
          child: ExcludeSemantics(
            child: SizedBox(
              height: 12,
              width: double.infinity,
              child: CustomPaint(
                painter: _WaveRibbonPainter(
                  waveColor: theme.info,
                ),
              ),
            ),
          ),
        );

      case PutarScreenDecor.arcadeHud:
        return IgnorePointer(
          child: ExcludeSemantics(
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.noScaling,
              ),
              child: Container(
                height: 19,
                width: double.infinity,
                color: theme.ink,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '1UP 000200',
                          style: TextStyle(
                            fontFamily: theme.fontFamily,
                            fontSize: 11,
                            fontWeight: theme.weightBold,
                            color: theme.secondary,
                            letterSpacing: 0.8,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.center,
                        child: Text(
                          'HI 212000',
                          style: TextStyle(
                            fontFamily: theme.fontFamily,
                            fontSize: 11,
                            fontWeight: theme.weightBold,
                            color: theme.secondary,
                            letterSpacing: 0.8,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < 3; i++) ...[
                          if (i > 0) const SizedBox(width: 3),
                          CustomPaint(
                            size: const Size(15, 13),
                            painter: _PixelHeartPainter(color: theme.primary),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

      case PutarScreenDecor.kawungRibbon:
        return IgnorePointer(
          child: ExcludeSemantics(
            child: SizedBox(
              height: screenDecorHeight(theme.screenDecor),
              width: double.infinity,
              child: CustomPaint(
                painter: _KawungRibbonPainter(
                  baseColor: theme.ink,
                  goldColor: theme.accentOrange,
                  lineColor: theme.secondary,
                ),
              ),
            ),
          ),
        );

      case PutarScreenDecor.sawahHills:
        return IgnorePointer(
          child: ExcludeSemantics(
            child: SizedBox(
              height: screenDecorHeight(theme.screenDecor),
              width: double.infinity,
              child: CustomPaint(
                painter: _SawahHillsPainter(
                  hillColor: theme.success,
                  darkColor: theme.ink,
                ),
              ),
            ),
          ),
        );

      case PutarScreenDecor.stupaStars:
        return IgnorePointer(
          child: ExcludeSemantics(
            child: SizedBox(
              height: screenDecorHeight(theme.screenDecor),
              width: double.infinity,
              child: CustomPaint(
                painter: _StupaStarsPainter(
                  bandColor: theme.accentPurple,
                  starColor: theme.secondary,
                  silhouetteColor: theme.ink,
                ),
              ),
            ),
          ),
        );

      case PutarScreenDecor.sakuraBranch:
        return IgnorePointer(
          child: ExcludeSemantics(
            child: SizedBox(
              height: screenDecorHeight(theme.screenDecor),
              width: double.infinity,
              child: CustomPaint(
                painter: _SakuraBranchPainter(
                  branchColor: theme.ink,
                  lightPetal: theme.accentPink,
                  darkPetal: theme.primary,
                ),
              ),
            ),
          ),
        );

      case PutarScreenDecor.kumoBanner:
        return IgnorePointer(
          child: ExcludeSemantics(
            child: SizedBox(
              height: screenDecorHeight(theme.screenDecor),
              width: double.infinity,
              child: CustomPaint(
                painter: _KumoBannerPainter(
                  darkColor: const Color(0xFF050607),
                  redColor: theme.danger,
                  cloudColor: const Color(0xFF1E2025),
                  strokeColor: theme.ink,
                ),
              ),
            ),
          ),
        );
    }
  }
}

class _KawungRibbonPainter extends CustomPainter {
  final Color baseColor;
  final Color goldColor;
  final Color lineColor;

  const _KawungRibbonPainter({
    required this.baseColor,
    required this.goldColor,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 390.0, 1.0);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 20),
      Paint()..color = baseColor,
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 20, 390, 2),
      Paint()..color = goldColor,
    );
    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (double cx = 14; cx < 390; cx += 28) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, 11), width: 20, height: 9),
        linePaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, 11), width: 9, height: 19),
        linePaint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _KawungRibbonPainter oldDelegate) =>
      oldDelegate.baseColor != baseColor ||
      oldDelegate.goldColor != goldColor ||
      oldDelegate.lineColor != lineColor;
}

class _SawahHillsPainter extends CustomPainter {
  final Color hillColor;
  final Color darkColor;

  const _SawahHillsPainter({
    required this.hillColor,
    required this.darkColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 390.0, 1.0);

    final back = Path()
      ..moveTo(0, 0)
      ..lineTo(390, 0)
      ..lineTo(390, 12)
      ..quadraticBezierTo(330, 22, 270, 12)
      ..quadraticBezierTo(210, 2, 150, 14)
      ..quadraticBezierTo(90, 26, 0, 12)
      ..close();
    canvas.drawPath(
      back,
      Paint()..color = hillColor.withValues(alpha: 0.55),
    );

    final mid = Path()
      ..moveTo(0, 0)
      ..lineTo(390, 0)
      ..lineTo(390, 8)
      ..quadraticBezierTo(320, 18, 250, 8)
      ..quadraticBezierTo(180, -2, 120, 10)
      ..quadraticBezierTo(60, 22, 0, 8)
      ..close();
    canvas.drawPath(mid, Paint()..color = hillColor);

    final front = Path()
      ..moveTo(0, 0)
      ..lineTo(390, 0)
      ..lineTo(390, 4)
      ..quadraticBezierTo(300, 12, 200, 4)
      ..quadraticBezierTo(100, -4, 0, 4)
      ..close();
    canvas.drawPath(
      front,
      Paint()..color = darkColor.withValues(alpha: 0.85),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SawahHillsPainter oldDelegate) =>
      oldDelegate.hillColor != hillColor || oldDelegate.darkColor != darkColor;
}

class _StupaStarsPainter extends CustomPainter {
  final Color bandColor;
  final Color starColor;
  final Color silhouetteColor;

  const _StupaStarsPainter({
    required this.bandColor,
    required this.starColor,
    required this.silhouetteColor,
  });

  static const _stars = <Offset>[
    Offset(40, 6),
    Offset(120, 10),
    Offset(200, 5),
    Offset(280, 9),
    Offset(350, 6),
    Offset(78, 14),
    Offset(320, 15),
  ];
  static const _stupas = <double>[30, 100, 195, 290, 360];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 390.0, 1.0);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 26),
      Paint()..color = bandColor.withValues(alpha: 0.35),
    );
    final starPaint = Paint()..color = starColor;
    for (final s in _stars) {
      canvas.drawCircle(s, 1.4, starPaint);
    }
    final silhouette = Paint()
      ..color = silhouetteColor.withValues(alpha: 0.78);
    for (final cx in _stupas) {
      canvas.save();
      canvas.translate(cx, 22);
      canvas.drawRect(const Rect.fromLTWH(-9, -3, 18, 3), silhouette);
      final dome = Path()
        ..moveTo(-7, -3)
        ..arcToPoint(
          const Offset(7, -3),
          radius: const Radius.circular(7),
          clockwise: true,
        )
        ..close();
      canvas.drawPath(dome, silhouette);
      canvas.drawRect(const Rect.fromLTWH(-0.8, -14, 1.6, 7), silhouette);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StupaStarsPainter oldDelegate) =>
      oldDelegate.bandColor != bandColor ||
      oldDelegate.starColor != starColor ||
      oldDelegate.silhouetteColor != silhouetteColor;
}

class _SakuraBranchPainter extends CustomPainter {
  final Color branchColor;
  final Color lightPetal;
  final Color darkPetal;

  const _SakuraBranchPainter({
    required this.branchColor,
    required this.lightPetal,
    required this.darkPetal,
  });

  static const _flowers = <List<double>>[
    // x, y, light(0)/dark(1)
    [355, -1, 0],
    [321, 1, 1],
    [287, -1, 0],
    [259, 6, 1],
    [15, -2, 0],
    [49, 4, 1],
  ];

  static const _petalCenters = <Offset>[
    Offset(10, 5),
    Offset(14.8, 8.5),
    Offset(12.9, 14),
    Offset(7.1, 14),
    Offset(5.2, 8.5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 390.0, 1.0);

    final branchPaint = Paint()
      ..color = branchColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    final rightBranch = Path()
      ..moveTo(390, 2)
      ..quadraticBezierTo(360, 8, 330, 5)
      ..quadraticBezierTo(300, 3, 268, 14);
    canvas.drawPath(rightBranch, branchPaint);
    final leftBranch = Path()
      ..moveTo(0, 3)
      ..quadraticBezierTo(30, 9, 58, 12);
    canvas.drawPath(leftBranch, branchPaint);

    for (final f in _flowers) {
      final fx = f[0];
      final fy = f[1];
      final petalColor = f[2] == 0 ? lightPetal : darkPetal;
      canvas.save();
      canvas.translate(fx, fy);
      canvas.scale(18.0 / 20.0, 18.0 / 20.0);
      final petalPaint = Paint()..color = petalColor;
      final outline = Paint()
        ..color = branchColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      for (final pc in _petalCenters) {
        canvas.drawCircle(pc, 3.8, petalPaint);
        canvas.drawCircle(pc, 3.8, outline);
      }
      canvas.drawCircle(
        const Offset(10, 10),
        2.0,
        Paint()..color = const Color(0xFFFFE08A),
      );
      canvas.drawCircle(const Offset(10, 10), 2.0, outline);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SakuraBranchPainter oldDelegate) =>
      oldDelegate.branchColor != branchColor ||
      oldDelegate.lightPetal != lightPetal ||
      oldDelegate.darkPetal != darkPetal;
}

class _KumoBannerPainter extends CustomPainter {
  final Color darkColor;
  final Color redColor;
  final Color cloudColor;
  final Color strokeColor;

  const _KumoBannerPainter({
    required this.darkColor,
    required this.redColor,
    required this.cloudColor,
    required this.strokeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 390.0, 1.0);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 14),
      Paint()..color = darkColor,
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 13, 390, 2),
      Paint()..color = redColor,
    );
    final cloudFill = Paint()..color = cloudColor;
    final cloudStroke = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (double gx = 6; gx <= 346; gx += 34) {
      canvas.save();
      canvas.translate(gx, 7);
      final circles = <List<double>>[
        [8, 8, 7],
        [18, 9, 8],
        [26, 8, 6],
      ];
      for (final c in circles) {
        final center = Offset(c[0], c[1]);
        canvas.drawCircle(center, c[2], cloudFill);
        canvas.drawCircle(center, c[2], cloudStroke);
      }
      canvas.restore();
    }
    canvas.drawCircle(
      const Offset(366, 9),
      7.0,
      Paint()..color = redColor,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _KumoBannerPainter oldDelegate) =>
      oldDelegate.darkColor != darkColor ||
      oldDelegate.redColor != redColor ||
      oldDelegate.cloudColor != cloudColor ||
      oldDelegate.strokeColor != strokeColor;
}

class _AwningPainter extends CustomPainter {
  final Color stripePrimary;
  final Color stripeCream;
  final Color borderColor;

  const _AwningPainter({
    required this.stripePrimary,
    required this.stripeCream,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stripeWidth = 26.0;
    final count = (size.width / stripeWidth).ceil() + 1;
    final strokePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    for (int i = 0; i < count; i++) {
      final left = i * stripeWidth;
      final right = left + stripeWidth;
      final fillPaint = Paint()
        ..color = i.isEven ? stripePrimary : stripeCream
        ..style = PaintingStyle.fill;

      // M x,0 H x+26 V 12 a 13 8 0 0 1 -26 0 Z
      final path = Path()
        ..moveTo(left, 0)
        ..lineTo(right, 0)
        ..lineTo(right, 12)
        ..arcTo(
          Rect.fromCenter(
            center: Offset(left + stripeWidth / 2, 12),
            width: stripeWidth,
            height: 16,
          ),
          0,
          3.141592653589793,
          false,
        )
        ..close();

      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AwningPainter oldDelegate) =>
      oldDelegate.stripePrimary != stripePrimary ||
      oldDelegate.stripeCream != stripeCream ||
      oldDelegate.borderColor != borderColor;
}

class _WaveRibbonPainter extends CustomPainter {
  final Color waveColor;

  const _WaveRibbonPainter({required this.waveColor});

  @override
  void paint(Canvas canvas, Size size) {
    const segWidth = 24.0;
    final count = (size.width / segWidth).ceil() + 1;
    final paint = Paint()
      ..color = waveColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final path = Path();
    for (int i = 0; i < count; i++) {
      final left = i * segWidth;
      final oval = Rect.fromCenter(
        center: Offset(left + 12, -2),
        width: 22,
        height: 22,
      );
      path.addArc(oval, 0.25, 2.64);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WaveRibbonPainter oldDelegate) =>
      oldDelegate.waveColor != waveColor;
}

class _PixelHeartPainter extends CustomPainter {
  final Color color;

  const _PixelHeartPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 17.5;
    final sy = size.height / 15.0;
    canvas.save();
    canvas.scale(sx, sy);

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const rects = <Rect>[
      Rect.fromLTWH(2.5, 0.0, 2.5, 2.5),
      Rect.fromLTWH(5.0, 0.0, 2.5, 2.5),
      Rect.fromLTWH(10.0, 0.0, 2.5, 2.5),
      Rect.fromLTWH(12.5, 0.0, 2.5, 2.5),
      Rect.fromLTWH(0.0, 2.5, 2.5, 2.5),
      Rect.fromLTWH(2.5, 2.5, 2.5, 2.5),
      Rect.fromLTWH(5.0, 2.5, 2.5, 2.5),
      Rect.fromLTWH(7.5, 2.5, 2.5, 2.5),
      Rect.fromLTWH(10.0, 2.5, 2.5, 2.5),
      Rect.fromLTWH(12.5, 2.5, 2.5, 2.5),
      Rect.fromLTWH(15.0, 2.5, 2.5, 2.5),
      Rect.fromLTWH(0.0, 5.0, 2.5, 2.5),
      Rect.fromLTWH(2.5, 5.0, 2.5, 2.5),
      Rect.fromLTWH(5.0, 5.0, 2.5, 2.5),
      Rect.fromLTWH(7.5, 5.0, 2.5, 2.5),
      Rect.fromLTWH(10.0, 5.0, 2.5, 2.5),
      Rect.fromLTWH(12.5, 5.0, 2.5, 2.5),
      Rect.fromLTWH(15.0, 5.0, 2.5, 2.5),
      Rect.fromLTWH(2.5, 7.5, 2.5, 2.5),
      Rect.fromLTWH(5.0, 7.5, 2.5, 2.5),
      Rect.fromLTWH(7.5, 7.5, 2.5, 2.5),
      Rect.fromLTWH(10.0, 7.5, 2.5, 2.5),
      Rect.fromLTWH(12.5, 7.5, 2.5, 2.5),
      Rect.fromLTWH(5.0, 10.0, 2.5, 2.5),
      Rect.fromLTWH(7.5, 10.0, 2.5, 2.5),
      Rect.fromLTWH(10.0, 10.0, 2.5, 2.5),
      Rect.fromLTWH(7.5, 12.5, 2.5, 2.5),
    ];
    for (final rect in rects) {
      canvas.drawRect(rect, fill);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PixelHeartPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Watermark kanji dekoratif (mis. Samurai Kumo) di belakang konten layar.
/// Non-interaktif, diabaikan pembaca layar, dan statis (aman untuk reduce motion).
class PutarWatermarkOverlay extends StatelessWidget {
  final PutarTheme theme;
  final String slot;

  const PutarWatermarkOverlay({
    super.key,
    required this.theme,
    this.slot = PutarWatermarkKeys.defaults,
  });

  @override
  Widget build(BuildContext context) {
    final glyph = theme.watermarkFor(slot);
    if (glyph.isEmpty) return const SizedBox.shrink();
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: Stack(
            children: [
              Positioned(
                right: -18,
                bottom: 60,
                child: Transform.rotate(
                  angle: -8 * math.pi / 180,
                  child: Opacity(
                    opacity: 0.06,
                    child: Text(
                      glyph,
                      style: theme.kanjiTextStyle(
                        fontSize: 230,
                        color: theme.ink,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Scaffold bertema yang memasang [PutarBackgroundLayer], watermark tema,
/// [PutarScreenDecorOverlay], dan [PutarScanlineOverlay] sesuai token [PutarTheme].
/// Untuk Pasar Malam & Kucing Manis (`solid` + `none` + `scanlineOpacity == 0`),
/// mengembalikan [Scaffold] standar agar pixel baseline tidak berubah sedikit pun.
class PutarScaffold extends StatelessWidget {
  final Widget body;
  final Color? backgroundColor;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool? resizeToAvoidBottomInset;
  final String? watermarkSlot;

  const PutarScaffold({
    super.key,
    required this.body,
    this.backgroundColor,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.resizeToAvoidBottomInset,
    this.watermarkSlot,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    final effectiveBg = backgroundColor ?? t.bg;
    final watermarkGlyph =
        t.watermarkFor(watermarkSlot ?? PutarWatermarkKeys.defaults);
    final hasWatermark = watermarkGlyph.isNotEmpty;
    final hasDecor = t.backgroundPattern != PutarBackgroundPattern.solid ||
        t.screenDecor != PutarScreenDecor.none ||
        t.scanlineOpacity > 0 ||
        hasWatermark;

    if (!hasDecor) {
      return Scaffold(
        backgroundColor: effectiveBg,
        appBar: appBar,
        body: body,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      );
    }

    final decorHeight = screenDecorHeight(t.screenDecor);
    final mq = MediaQuery.of(context);
    final topSafe = mq.padding.top;

    final Widget chromeBody = Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: PutarBackgroundLayer(
            theme: t,
            baseColorOverride: backgroundColor,
          ),
        ),
        if (hasWatermark)
          Positioned.fill(
            child: PutarWatermarkOverlay(
              theme: t,
              slot: watermarkSlot ?? PutarWatermarkKeys.defaults,
            ),
          ),
        if (appBar == null)
          MediaQuery(
            data: mq.copyWith(
              padding: mq.padding.copyWith(top: topSafe + decorHeight),
              viewPadding:
                  mq.viewPadding.copyWith(top: mq.viewPadding.top + decorHeight),
            ),
            child: body,
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: topSafe + decorHeight),
              MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: appBar!,
              ),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: body,
                ),
              ),
            ],
          ),
        if (t.screenDecor != PutarScreenDecor.none)
          Positioned(
            top: topSafe,
            left: 0,
            right: 0,
            child: PutarScreenDecorOverlay(theme: t),
          ),
        if (t.scanlineOpacity > 0)
          Positioned.fill(
            child: PutarScanlineOverlay(theme: t),
          ),
      ],
    );

    return Scaffold(
      backgroundColor: effectiveBg,
      body: chromeBody,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );
  }
}
