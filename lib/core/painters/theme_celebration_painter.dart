import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/putar_theme.dart';
import 'confetti_painter.dart';

/// Widget perayaan akhir sesi yang otomatis memilih gaya sesuai
/// [PutarTheme.celebration] (`confetti`, `hearts`, `chiliStamps`,
/// `beachBubbles`, `pixelClear`) secara deterministik dan ramah reduce-motion.
class ThemeCelebrationField extends StatelessWidget {
  final int particleCount;
  final int seed;

  const ThemeCelebrationField({
    super.key,
    this.particleCount = 45,
    this.seed = 2026,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    switch (t.celebration) {
      case PutarCelebrationStyle.confetti:
        return ConfettiField(particleCount: particleCount);
      case PutarCelebrationStyle.hearts:
        return HeartConfettiField(particleCount: math.min(particleCount, 28));
      case PutarCelebrationStyle.chiliStamps:
        return ChiliConfettiField(
          particleCount: math.min(particleCount, 30),
          seed: seed,
        );
      case PutarCelebrationStyle.beachBubbles:
        return BeachBubblesField(
          particleCount: math.min(particleCount, 24),
          seed: seed,
        );
      case PutarCelebrationStyle.pixelClear:
        return PixelConfettiField(
          particleCount: math.min(particleCount, 32),
          seed: seed,
        );
      case PutarCelebrationStyle.goldDiamonds:
      case PutarCelebrationStyle.riceGrains:
      case PutarCelebrationStyle.fireflies:
      case PutarCelebrationStyle.sakuraPetals:
      case PutarCelebrationStyle.kumoClouds:
        return _MotifCelebrationField(
          particleCount: math.min(particleCount, 28),
          seed: seed,
        );
    }
  }
}

/// Field perayaan khas 5 tema baru (berlian emas, bulir padi, kunang-kunang,
/// kelopak sakura, awan kumo). Deterministik, ramah reduce-motion, dan
/// mengikuti `theme.scaleDuration` (1.2x untuk keluarga Bk/Sw/Lc).
class _MotifCelebrationField extends StatefulWidget {
  final int particleCount;
  final int seed;

  const _MotifCelebrationField({
    required this.particleCount,
    required this.seed,
  });

  @override
  State<_MotifCelebrationField> createState() => _MotifCelebrationFieldState();
}

class _MotifCelebrationFieldState extends State<_MotifCelebrationField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static Duration _baseCycle(PutarCelebrationStyle style) {
    switch (style) {
      case PutarCelebrationStyle.goldDiamonds:
        return const Duration(milliseconds: 3600);
      case PutarCelebrationStyle.riceGrains:
        return const Duration(milliseconds: 3800);
      case PutarCelebrationStyle.fireflies:
        return const Duration(seconds: 60);
      case PutarCelebrationStyle.sakuraPetals:
        return const Duration(milliseconds: 4000);
      case PutarCelebrationStyle.kumoClouds:
        return const Duration(milliseconds: 5000);
      default:
        return const Duration(milliseconds: 4000);
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final t = context.putarTheme;
    _controller.duration = t.scaleDuration(_baseCycle(t.celebration));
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
    final t = context.putarTheme;
    final style = t.celebration;
    final List<Color> palette;
    switch (style) {
      case PutarCelebrationStyle.goldDiamonds:
        palette = [t.accentOrange, t.primary, t.secondary];
      case PutarCelebrationStyle.riceGrains:
        palette = [t.secondary];
      case PutarCelebrationStyle.fireflies:
        palette = [t.secondary];
      case PutarCelebrationStyle.sakuraPetals:
        palette = [t.accentPink, t.primary];
      case PutarCelebrationStyle.kumoClouds:
        palette = [t.danger, t.ink];
      default:
        palette = [t.secondary];
    }
    final specs = _generateSpecs(
      count: widget.particleCount,
      seed: widget.seed,
      palette: palette,
    );

    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _MotifCelebrationPainter(
                  style: style,
                  specs: specs,
                  progress: _controller.value,
                  theme: t,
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

class _MotifCelebrationPainter extends CustomPainter {
  final PutarCelebrationStyle style;
  final List<CelebrationParticleSpec> specs;
  final double progress;
  final PutarTheme theme;

  const _MotifCelebrationPainter({
    required this.style,
    required this.specs,
    required this.progress,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    switch (style) {
      case PutarCelebrationStyle.goldDiamonds:
        _paintDiamonds(canvas, size);
        return;
      case PutarCelebrationStyle.riceGrains:
        _paintRiceGrains(canvas, size);
        return;
      case PutarCelebrationStyle.fireflies:
        _paintFireflies(canvas, size);
        return;
      case PutarCelebrationStyle.sakuraPetals:
        _paintSakuraPetals(canvas, size);
        return;
      case PutarCelebrationStyle.kumoClouds:
        _paintKumoClouds(canvas, size);
        return;
      default:
        return;
    }
  }

  void _paintDiamonds(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = theme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final fill = Paint()..style = PaintingStyle.fill;
    for (final p in specs) {
      final phase = (p.startY + progress * p.speed) % 1.0;
      final px = p.x * size.width +
          math.sin(progress * math.pi * 2 + p.startY * 6) * p.driftAmp;
      final py = -30 + phase * (size.height + 60);
      final angle = p.rotation + progress * p.rotationSpeed * 1.6 + math.pi / 4;
      fill.color = p.color.withValues(alpha: (1.0 - phase).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(angle);
      final rect = Rect.fromCenter(center: Offset.zero, width: 12, height: 12);
      canvas.drawRect(rect, fill);
      canvas.drawRect(rect, outline);
      canvas.restore();
    }
  }

  void _paintRiceGrains(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = theme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final fill = Paint()..style = PaintingStyle.fill;
    for (final p in specs) {
      final phase = (p.startY + progress * p.speed) % 1.0;
      final px = p.x * size.width +
          math.sin(progress * math.pi * 2 + p.startY * 5) * p.driftAmp;
      final py = -30 + phase * (size.height + 60);
      final alpha = (1.0 - phase).clamp(0.0, 1.0);
      fill.color = p.color.withValues(alpha: alpha);
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(p.rotation + progress * p.rotationSpeed);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: 8,
        height: 16,
      );
      canvas.drawOval(rect, fill);
      canvas.drawOval(rect, outline..color = theme.ink.withValues(alpha: alpha));
      canvas.restore();
    }
  }

  void _paintFireflies(Canvas canvas, Size size) {
    const diameters = <double>[10.0, 16.0, 22.0];
    const durations = <double>[4.0, 5.0, 6.0];
    final elapsed = progress * 60.0;
    final gold = theme.secondary;
    for (int i = 0; i < specs.length; i++) {
      final p = specs[i];
      final variant = i % 3;
      final duration = durations[variant];
      final delay = p.startY * duration;
      final t = ((elapsed + delay) % duration) / duration;
      final x = (0.03 + p.x * 0.92) * size.width;
      final rise = t * math.min(size.height * 0.85, 640.0);
      final y = size.height + 30 - rise;
      final opacity = t < 0.15
          ? (t / 0.15).clamp(0.0, 1.0) * 0.9
          : (0.9 * (1.0 - (t - 0.15) / 0.85)).clamp(0.0, 0.9);
      if (opacity <= 0) continue;
      final d = diameters[variant];
      canvas.drawCircle(
        Offset(x, y),
        d / 2 + 3.0,
        Paint()
          ..color = gold.withValues(alpha: opacity * 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0),
      );
      canvas.drawCircle(
        Offset(x, y),
        d / 2,
        Paint()..color = gold.withValues(alpha: opacity),
      );
    }
  }

  void _paintSakuraPetals(Canvas canvas, Size size) {
    const baseSizes = <double>[18.0, 22.0, 26.0];
    final source = Path()
      ..moveTo(10, 19)
      ..cubicTo(3, 14, 2, 6, 7, 2)
      ..quadraticBezierTo(10, 4, 13, 2)
      ..cubicTo(18, 6, 17, 14, 10, 19)
      ..close();
    final fill = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < specs.length; i++) {
      final p = specs[i];
      final phase = (p.startY + progress * p.speed) % 1.0;
      final px = p.x * size.width +
          math.sin(progress * math.pi * 2 + p.startY * 6) * p.driftAmp;
      final py = -30 + phase * (size.height + 60);
      final alpha = (1.0 - phase).clamp(0.0, 1.0);
      final petalSize = baseSizes[i % 3];
      final scale = petalSize / 20.0;
      fill.color = p.color.withValues(alpha: alpha);
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(p.rotation + progress * p.rotationSpeed * 1.5);
      canvas.scale(scale, scale);
      canvas.translate(-10, -10);
      canvas.drawPath(source, fill);
      canvas.restore();
    }
  }

  void _paintKumoClouds(Canvas canvas, Size size) {
    final cloud = Path()
      ..moveTo(6, 16)
      ..arcToPoint(
        const Offset(5.6, 7),
        radius: const Radius.circular(4.5),
        clockwise: true,
      )
      ..arcToPoint(
        const Offset(17, 5),
        radius: const Radius.circular(6),
        clockwise: true,
      )
      ..arcToPoint(
        const Offset(22, 10),
        radius: const Radius.circular(5),
        clockwise: true,
      )
      ..arcToPoint(
        const Offset(22, 16),
        radius: const Radius.circular(3.6),
        clockwise: true,
      )
      ..close();
    final outline = Paint()
      ..color = theme.onLight ?? const Color(0xFF0D0E11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..style = PaintingStyle.fill;
    for (final p in specs) {
      final phase = (p.startY + progress * p.speed) % 1.0;
      final px = p.x * size.width +
          math.sin(progress * math.pi * 2 + p.startY * 5) * p.driftAmp;
      final py = -30 + phase * (size.height + 60);
      final alpha = (1.0 - phase).clamp(0.0, 1.0);
      fill.color = p.color.withValues(alpha: alpha);
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(p.rotation + progress * p.rotationSpeed * 1.2);
      canvas.scale(30.0 / 28.0, 19.0 / 18.0);
      canvas.translate(-14, -9);
      canvas.drawPath(cloud, fill);
      canvas.drawPath(
        cloud,
        outline..color = outline.color.withValues(alpha: alpha),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _MotifCelebrationPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.progress != progress ||
      oldDelegate.theme.id != theme.id ||
      oldDelegate.specs != specs;
}

class CelebrationParticleSpec {
  final double x;
  final double startY;
  final double speed;
  final double rotation;
  final double rotationSpeed;
  final double driftAmp;
  final int variant;
  final Color color;

  const CelebrationParticleSpec({
    required this.x,
    required this.startY,
    required this.speed,
    required this.rotation,
    required this.rotationSpeed,
    required this.driftAmp,
    required this.variant,
    required this.color,
  });
}

List<CelebrationParticleSpec> _generateSpecs({
  required int count,
  required int seed,
  required List<Color> palette,
}) {
  final rng = math.Random(seed);
  return List<CelebrationParticleSpec>.generate(count, (i) {
    return CelebrationParticleSpec(
      x: rng.nextDouble(),
      startY: rng.nextDouble(),
      speed: 0.55 + rng.nextDouble() * 0.65,
      rotation: rng.nextDouble() * math.pi * 2,
      rotationSpeed: (rng.nextDouble() - 0.5) * 4.0,
      driftAmp: 8.0 + rng.nextDouble() * 14.0,
      variant: i % 3,
      color: palette[i % palette.length],
    );
  });
}

/// Efek taburan cabai warung jatuh untuk tema Warung Senja.
class ChiliConfettiField extends StatefulWidget {
  final int particleCount;
  final int seed;

  const ChiliConfettiField({
    super.key,
    this.particleCount = 26,
    this.seed = 2026,
  });

  @override
  State<ChiliConfettiField> createState() => _ChiliConfettiFieldState();
}

class _ChiliConfettiFieldState extends State<ChiliConfettiField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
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
    final t = context.putarTheme;
    final palette = <Color>[
      t.primary,
      t.danger,
      t.secondary,
      t.accentGreen,
    ];
    final specs = _generateSpecs(
      count: widget.particleCount,
      seed: widget.seed,
      palette: palette,
    );

    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: ChiliConfettiPainter(
                specs: specs,
                progress: _controller.value,
                inkColor: t.ink,
                stemColor: t.accentGreen,
              ),
              child: const SizedBox.expand(),
            );
          },
        ),
      ),
    );
  }
}

class ChiliConfettiPainter extends CustomPainter {
  final List<CelebrationParticleSpec> specs;
  final double progress;
  final Color inkColor;
  final Color stemColor;

  const ChiliConfettiPainter({
    required this.specs,
    required this.progress,
    required this.inkColor,
    required this.stemColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final strokePaint = Paint()
      ..color = inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;

    for (final p in specs) {
      final yNorm = (p.startY + progress * p.speed) % 1.15 - 0.08;
      final px = p.x * size.width +
          math.sin(progress * math.pi * 2 + p.startY * 6) * p.driftAmp;
      final py = yNorm * size.height;
      final angle = p.rotation + progress * p.rotationSpeed;

      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(angle);

      // Bentuk cabai memanjang 9x24 (radius atas 5, bawah 2)
      final chiliRRect = RRect.fromLTRBAndCorners(
        -4.5,
        -12,
        4.5,
        12,
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
        bottomLeft: const Radius.circular(2),
        bottomRight: const Radius.circular(2),
      );
      canvas.drawRRect(
        chiliRRect,
        Paint()
          ..color = p.color
          ..style = PaintingStyle.fill,
      );
      canvas.drawRRect(chiliRRect, strokePaint);

      // Tangkai hijau kecil di atas
      canvas.drawLine(
        const Offset(0, -12),
        const Offset(1.5, -16),
        Paint()
          ..color = stemColor
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant ChiliConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.inkColor != inkColor ||
      oldDelegate.specs != specs;
}

/// Efek gelembung pantai naik ke atas untuk tema Pantai Santai.
class BeachBubblesField extends StatefulWidget {
  final int particleCount;
  final int seed;

  const BeachBubblesField({
    super.key,
    this.particleCount = 22,
    this.seed = 2027,
  });

  @override
  State<BeachBubblesField> createState() => _BeachBubblesFieldState();
}

class _BeachBubblesFieldState extends State<BeachBubblesField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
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
    final t = context.putarTheme;
    final specs = _generateSpecs(
      count: widget.particleCount,
      seed: widget.seed,
      palette: <Color>[
        t.surface.withValues(alpha: 0.55),
        t.accentBlue.withValues(alpha: 0.32),
        t.secondary.withValues(alpha: 0.32),
      ],
    );

    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: BeachBubblesPainter(
                specs: specs,
                progress: _controller.value,
                inkColor: t.ink,
                shineColor: t.surface,
              ),
              child: const SizedBox.expand(),
            );
          },
        ),
      ),
    );
  }
}

class BeachBubblesPainter extends CustomPainter {
  final List<CelebrationParticleSpec> specs;
  final double progress;
  final Color inkColor;
  final Color shineColor;

  const BeachBubblesPainter({
    required this.specs,
    required this.progress,
    required this.inkColor,
    required this.shineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final strokePaint = Paint()
      ..color = inkColor.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    final shinePaint = Paint()
      ..color = shineColor.withValues(alpha: 0.9)
      ..style = PaintingStyle.fill;

    const sizes = <double>[14.0, 22.0, 30.0];

    for (final p in specs) {
      // Gelembung naik dari bawah ke atas
      final yNorm = 1.08 - ((p.startY + progress * p.speed) % 1.2);
      final px = p.x * size.width +
          math.sin(progress * math.pi * 2 + p.startY * 5) * p.driftAmp;
      final py = yNorm * size.height;
      final diameter = sizes[p.variant % sizes.length];
      final radius = diameter / 2;

      canvas.drawCircle(
        Offset(px, py),
        radius,
        Paint()
          ..color = p.color
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(Offset(px, py), radius, strokePaint);
      canvas.drawCircle(
        Offset(px - radius * 0.35, py - radius * 0.35),
        math.max(1.8, radius * 0.2),
        shinePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant BeachBubblesPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.inkColor != inkColor ||
      oldDelegate.specs != specs;
}

/// Efek konfeti kotak pixel tajam ber-step untuk tema Arcade Retro.
class PixelConfettiField extends StatefulWidget {
  final int particleCount;
  final int seed;

  const PixelConfettiField({
    super.key,
    this.particleCount = 30,
    this.seed = 2028,
  });

  @override
  State<PixelConfettiField> createState() => _PixelConfettiFieldState();
}

class _PixelConfettiFieldState extends State<PixelConfettiField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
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
    final t = context.putarTheme;
    final palette = <Color>[
      t.secondary,
      t.accentGreen,
      t.info,
      t.primary,
      t.accentPurple,
    ];
    final specs = _generateSpecs(
      count: widget.particleCount,
      seed: widget.seed,
      palette: palette,
    );

    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            // Gerakan diskrit ala retro 20 langkah
            final stepped = (_controller.value * 20.0).floorToDouble() / 20.0;
            return CustomPaint(
              painter: PixelConfettiPainter(
                specs: specs,
                progress: stepped,
                inkColor: t.ink,
              ),
              child: const SizedBox.expand(),
            );
          },
        ),
      ),
    );
  }
}

class PixelConfettiPainter extends CustomPainter {
  final List<CelebrationParticleSpec> specs;
  final double progress;
  final Color inkColor;

  const PixelConfettiPainter({
    required this.specs,
    required this.progress,
    required this.inkColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final fillPaint = Paint()..isAntiAlias = false;
    final strokePaint = Paint()
      ..isAntiAlias = false
      ..color = inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (final p in specs) {
      final yNorm = (p.startY + progress * p.speed) % 1.15 - 0.08;
      final px = p.x * size.width;
      final py = yNorm * size.height;
      final rect = p.variant == 0
          ? Rect.fromCenter(center: Offset(px, py), width: 10, height: 16)
          : p.variant == 1
              ? Rect.fromCenter(center: Offset(px, py), width: 14, height: 10)
              : Rect.fromCenter(center: Offset(px, py), width: 12, height: 12);

      fillPaint.color = p.color;
      canvas.drawRect(rect, fillPaint);
      canvas.drawRect(rect, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant PixelConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.inkColor != inkColor ||
      oldDelegate.specs != specs;
}
