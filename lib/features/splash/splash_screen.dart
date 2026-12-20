import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/painters/confetti_painter.dart';
import '../../core/painters/gloss_painter.dart';
import '../../core/painters/mochi_painter.dart';
import '../../core/painters/paw_painter.dart';
import '../../core/painters/theme_mascot_painter.dart';
import '../../core/theme/putar_theme.dart';
import '../../core/widgets/themed_decorations.dart';
import '../../core/utils/sound_service.dart';
import '../../core/group/services/group_auth_service.dart';
import '../../data/database_provider.dart';

/// Splash Screen resmi sesuai design/source/Splash.dc.html
/// - Timeline referensi 6000ms dijalankan dalam 3600ms (faktor 0.6)
/// - Background sinar 40 detik linear infinite
/// - 8 irisan roda masuk dari luar lalu berputar tepat ke irisan Mint di jam 12
/// - Suara splash_jingle.wav diputar di frame awal
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  // Controller sinar latar berputar kontinu 40s (48s untuk tema motionScale 1.2)
  late AnimationController _raysController;

  // Single AnimationController untuk timeline utama 3600ms (4320ms untuk 1.2x)
  late AnimationController _mainController;

  late Duration _raysDuration;
  late Duration _mainDuration;
  late Duration _fallbackDuration;

  bool _sequenceStarted = false;
  bool _isNavigating = false;
  bool _didTriggerKucingMeow = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sequenceStarted) return;
    _sequenceStarted = true;

    final theme = context.putarTheme;
    // Tema keluarga Batik Sogan/Sawah Teduh/Langit Candi bergerak 20% lebih
    // lambat lewat motionScale; tema lama & Sakura/Samurai tetap 1.0.
    _mainDuration = theme.scaleDuration(const Duration(milliseconds: 3600));
    _raysDuration = theme.scaleDuration(const Duration(seconds: 40));
    _fallbackDuration = _mainDuration + const Duration(milliseconds: 200);

    _raysController = AnimationController(
      vsync: this,
      duration: _raysDuration,
    )..repeat();

    _mainController = AnimationController(
      vsync: this,
      duration: _mainDuration,
    );

    _startSplashSequence();
  }

  void _startSplashSequence() {
    // 1. Timer cadangan keras: PASTI pindah layar setelah durasi main + 200ms
    //    (3800ms untuk tema lama, 4520ms untuk keluarga 1.2x).
    Future.delayed(_fallbackDuration, () {
      if (mounted) _checkAndNavigate();
    });

    // 2. Mulai jingle splash yang sudah di-prepare & animasi timeline utama.
    SoundService.instance.playPreparedSplashJingle(volume: 1.0);
    _mainController.forward().then((_) {
      if (mounted) _checkAndNavigate();
    });

    // 3. Jalankan background initialization secara paralel
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Beri ruang 250ms agar MediaPlayer splash mulai mulus sebelum pra-decode 23 SoundPool SFX
      await Future.delayed(const Duration(milliseconds: 250));
      await SoundService.instance.initialize();

      if (!mounted) return;
      // Inisialisasi database Drift & default pools
      final db = ref.read(databaseProvider);
      await db.customSelect('SELECT 1').get();
    } catch (e) {
      debugPrint('Initialization error: $e');
    }
  }

  Future<void> _checkAndNavigate() async {
    if (!mounted || _isNavigating) return;
    _isNavigating = true;

    // Aturan BGM 1: musik latar mulai setelah splash selesai.
    SoundService.instance.onSplashCompleted();

    try {
      SharedPreferences? prefs;
      try {
        prefs = ref.read(sharedPreferencesProvider);
      } catch (_) {
        prefs = await SharedPreferences.getInstance();
      }
      final hasCompletedOnboarding = (prefs?.getBool('has_seen_onboarding') ?? false) ||
          (prefs?.getBool('has_completed_onboarding') ?? false);

      if (!mounted) return;
      try {
        if (!hasCompletedOnboarding) {
          context.go('/onboarding');
        } else {
          context.go('/');
        }
      } catch (_) {
        // Fallback jika dijalankan di context tanpa GoRouter (misal widget test)
      }
    } catch (_) {
      if (mounted) {
        try {
          context.go('/');
        } catch (_) {}
      }
    }
  }

  @override
  void dispose() {
    _raysController.dispose();
    _mainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disableAnimations && _mainController.value < 1.0) {
      _mainController.value = 1.0;
      Future.delayed(const Duration(milliseconds: 600), _checkAndNavigate);
    }

    final theme = context.putarTheme;

    if (theme.splashStyle == PutarSplashStyle.kucing) {
      return _buildKucingSplash(context, theme);
    }

    final isNewThemedSplash = switch (theme.splashStyle) {
      PutarSplashStyle.batikSogan ||
      PutarSplashStyle.sawahTeduh ||
      PutarSplashStyle.langitCandi ||
      PutarSplashStyle.sakuraPink ||
      PutarSplashStyle.samuraiKumo =>
        true,
      _ => false,
    };
    if (isNewThemedSplash) {
      return _buildThemedSplash(
        context,
        theme,
        disableAnimations: disableAnimations,
      );
    }

    final topSafe = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: theme.secondary, // #FFD23F
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Sinar latar berputar kontinu 40s (1200x1200)
          Center(
            child: AnimatedBuilder(
              animation: _raysController,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _raysController.value * 2 * math.pi,
                  child: child,
                );
              },
              child: RepaintBoundary(
                child: CustomPaint(
                  size: const Size(1200, 1200),
                  painter: _RaysPainter(
                    primaryColor: theme.splashRayPrimary,
                    secondaryColor: theme.splashRaySecondary,
                  ),
                ),
              ),
            ),
          ),

          // 2. Timeline visual utama (Roda, lampu, irisan, pointer, partikel, teks, bar)
          AnimatedBuilder(
            animation: _mainController,
            builder: (context, _) {
              final t = _mainController.value; // progress 0.0 sampai 1.0

              return Stack(
                children: [
                  // 10 Lingkaran Meletup (54% - 76%)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _BurstingCirclesPainter(progress: t, theme: theme),
                    ),
                  ),

                  // Area Roda Tengah (300x300)
                  Align(
                    alignment: const Alignment(0, -0.32),
                    child: _buildWheelSection(t, theme),
                  ),

                  // Wordmark "putar jajan" & Pill Tagline "Putar. Terima. Jajan."
                  Align(
                    alignment: const Alignment(0, 0.38),
                    child: _buildWordmarkAndTagline(t, theme),
                  ),

                  // Loading Bar / INSERT COIN di bagian bawah
                  Align(
                    alignment: const Alignment(0, 0.82),
                    child: _buildLoadingBar(
                      t,
                      theme,
                      disableAnimations: disableAnimations,
                    ),
                  ),
                ],
              );
            },
          ),

          // 3. Maskot mengapung kanan-bawah untuk Warung Senja / Pantai Santai / Arcade Retro
          if (theme.mascot != null)
            Positioned(
              right: 16,
              bottom: 100,
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _raysController,
                  builder: (context, child) {
                    final floatDy = disableAnimations
                        ? 0.0
                        : -6.0 * math.sin(_raysController.value * math.pi * 8);
                    return Transform.translate(
                      offset: Offset(0, floatDy),
                      child: child,
                    );
                  },
                  child: ThemeMascotWidget(
                    size: theme.mascot == PutarMascotKind.pixelCoin ? 64 : 74,
                    expression: MochiExpression.happy,
                    animate: false,
                    interactive: false,
                    excludeSemantics: true,
                  ),
                ),
              ),
            ),

          // 4. Hiasan atas non-interaktif (Tenda warung / Ombak / HUD Arcade)
          if (theme.screenDecor != PutarScreenDecor.none)
            Positioned(
              top: topSafe,
              left: 0,
              right: 0,
              child: PutarScreenDecorOverlay(theme: theme),
            ),

          // 5. Scanline CRT tipis untuk tema arcade
          if (theme.scanlineOpacity > 0)
            Positioned.fill(
              child: PutarScanlineOverlay(theme: theme),
            ),
        ],
      ),
    );
  }

  Widget _buildThemedSplash(
    BuildContext context,
    PutarTheme theme, {
    required bool disableAnimations,
  }) {
    final topSafe = MediaQuery.paddingOf(context).top;
    final isBatikSplash =
        theme.backgroundPattern == PutarBackgroundPattern.kawungDots;
    final isRoundMascot = theme.splashStyle == PutarSplashStyle.sakuraPink ||
        theme.splashStyle == PutarSplashStyle.samuraiKumo;
    final mascotSize = isRoundMascot ? 96.0 : 86.0;
    final mascotRight = isRoundMascot ? 12.0 : 16.0;
    final mascotBottom = isRoundMascot ? 96.0 : 100.0;
    final floatPeriod =
        theme.scaleDuration(const Duration(milliseconds: 2400));

    return Scaffold(
      backgroundColor: theme.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Latar khas tema: kawung, gradien sawah/candi, sakura, atau sumi.
          Positioned.fill(
            child: PutarBackgroundLayer(
              theme: theme,
              baseColorOverride:
                  isBatikSplash ? theme.splashRayPrimary : null,
            ),
          ),

          // Seluruh komposisi 390x844 dari HTML diskalakan utuh agar proporsi
          // tetap sama di 320dp maupun 390dp, termasuk saat textScale 1.3.
          Positioned.fill(
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.noScaling,
              ),
              child: FittedBox(
                fit: BoxFit.contain,
                alignment: Alignment.center,
                child: SizedBox(
                  width: 390,
                  height: 844,
                  child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Watermark kanji (hanya tema yang punya peta watermark).
                    Positioned.fill(
                      child: PutarWatermarkOverlay(
                        theme: theme,
                        slot: PutarWatermarkKeys.splash,
                      ),
                    ),

                    // Sinar berputar: 1200x1200 dengan pusat (195, 380).
                    Positioned(
                      left: -405,
                      top: -220,
                      width: 1200,
                      height: 1200,
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          child: RepaintBoundary(
                            child: AnimatedBuilder(
                              animation: _raysController,
                              builder: (context, child) {
                                return Transform.rotate(
                                  angle: _raysController.value * 2 * math.pi,
                                  child: child,
                                );
                              },
                              child: CustomPaint(
                                painter: _RaysPainter(
                                  primaryColor: theme.splashRayPrimary,
                                  secondaryColor: theme.splashRaySecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Timeline roda, ledakan, wordmark, tagline, loading bar.
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _mainController,
                        builder: (context, _) {
                          final progress = _mainController.value;
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: CustomPaint(
                                    painter: _ThemedSplashBurstPainter(
                                      progress: progress,
                                      theme: theme,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 45,
                                top: 230,
                                width: 300,
                                height: 300,
                                child: _buildThemedWheel(progress, theme),
                              ),
                              Positioned(
                                left: 16,
                                right: 16,
                                top: 560,
                                child: _buildThemedWordmark(progress, theme),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 64,
                                child:
                                    _buildThemedLoadingBar(progress, theme),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    // Maskot kanan-bawah dengan float lembut (statis saat
                    // reduce-motion), non-interaktif dan di luar semantics.
                    Positioned(
                      right: mascotRight,
                      bottom: mascotBottom,
                      width: mascotSize,
                      height: mascotSize,
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          child: AnimatedBuilder(
                            animation: _raysController,
                            builder: (context, child) {
                              final periodSeconds =
                                  floatPeriod.inMicroseconds /
                                      Duration.microsecondsPerSecond;
                              final elapsedSeconds =
                                  _raysController.value *
                                      _raysDuration.inMicroseconds /
                                      Duration.microsecondsPerSecond;
                              final floatDy = disableAnimations
                                  ? 0.0
                                  : -5.0 *
                                      (1 -
                                          math.cos(
                                            2 *
                                                math.pi *
                                                elapsedSeconds /
                                                periodSeconds,
                                          ));
                              return Transform.translate(
                                offset: Offset(0, floatDy),
                                child: child,
                              );
                            },
                            child: ThemeMascotWidget(
                              size: mascotSize,
                              expression: MochiExpression.happy,
                              animate: false,
                              interactive: false,
                              excludeSemantics: true,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

          // Hiasan atas (pita kawung, bukit sawah, stupa, dahan sakura, kumo).
          if (theme.screenDecor != PutarScreenDecor.none)
            Positioned(
              top: topSafe,
              left: 0,
              right: 0,
              child: PutarScreenDecorOverlay(theme: theme),
            ),

          if (theme.scanlineOpacity > 0)
            Positioned.fill(child: PutarScanlineOverlay(theme: theme)),
        ],
      ),
    );
  }

  Widget _buildThemedWheel(double progress, PutarTheme theme) {
    double scale = 1.0;
    double opacity = 1.0;
    if (progress < 0.16) {
      final eased = const Cubic(0.2, 1.2, 0.3, 1.0)
          .transform((progress / 0.16).clamp(0.0, 1.0));
      scale = 0.4 + 0.6 * eased;
      opacity = eased.clamp(0.0, 1.0);
    } else if (progress > 0.92) {
      final eased = const Cubic(0.2, 1.2, 0.3, 1.0)
          .transform(((progress - 0.92) / 0.08).clamp(0.0, 1.0));
      scale = 1.0 - 0.04 * eased;
      opacity = (1.0 - eased).clamp(0.0, 1.0);
    }

    return Transform.scale(
      scale: scale,
      child: Opacity(
        opacity: opacity,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _ThemedSplashWheelPainter(
              progress: progress,
              theme: theme,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThemedWordmark(double progress, PutarTheme theme) {
    final wordState = _themedWmState(progress);
    final taglineState = _themedWmState(progress - 0.02);
    final taglineTextColor = theme.textOn(theme.surface);

    Widget pill = Container(
      constraints: const BoxConstraints(maxWidth: 358),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(theme.chipRadius),
        border: Border.all(color: theme.ink, width: theme.borderWidth),
        boxShadow: _themedTaglineShadows(theme),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          theme.text(PutarCopyKeys.splashTagline),
          maxLines: 1,
          style: theme.titleMedium.copyWith(
            fontSize: 15,
            fontWeight: theme.weightExtraBold,
            color: taglineTextColor,
          ),
        ),
      ),
    );

    if (theme.buttonHighlightColor != null) {
      pill = CustomPaint(
        foregroundPainter: InnerTopHighlightPainter(
          color: theme.buttonHighlightColor!,
          radius: theme.chipRadius,
          inset: theme.borderWidth,
          height: 3,
        ),
        child: pill,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.translate(
          offset: Offset(0, wordState.dy),
          child: Opacity(
            opacity: wordState.opacity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'putar jajan',
                maxLines: 1,
                style: theme.displayLarge.copyWith(
                  fontSize: 54,
                  fontWeight: theme.weightExtraBold,
                  color: theme.ink,
                  height: 1.0,
                  shadows: [
                    Shadow(
                      offset: const Offset(3, 3),
                      color: theme.bg,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Transform.translate(
          offset: Offset(0, taglineState.dy),
          child: Opacity(
            opacity: taglineState.opacity,
            child: pill,
          ),
        ),
      ],
    );
  }

  List<BoxShadow> _themedTaglineShadows(PutarTheme theme) {
    switch (theme.splashStyle) {
      case PutarSplashStyle.batikSogan:
      case PutarSplashStyle.sawahTeduh:
      case PutarSplashStyle.langitCandi:
        return [
          BoxShadow(
            color: theme.ink,
            offset: theme.smallShadowOffset,
            blurRadius: 0,
          ),
        ];
      case PutarSplashStyle.sakuraPink:
        return [
          BoxShadow(
            color: theme.ink,
            offset: theme.smallShadowOffset,
            blurRadius: 0,
          ),
          BoxShadow(
            color: theme.glowColor ?? Colors.transparent,
            offset: const Offset(0, 9),
            blurRadius: 16,
          ),
        ];
      case PutarSplashStyle.samuraiKumo:
        return [
          BoxShadow(
            color: theme.danger,
            offset: theme.smallShadowOffset,
            blurRadius: 0,
          ),
        ];
      default:
        return const [];
    }
  }

  Widget _buildThemedLoadingBar(double progress, PutarTheme theme) {
    final easedFill = progress <= 0
        ? 0.0
        : const Cubic(0.4, 0, 0.2, 1.0)
            .transform((progress / 0.85).clamp(0.0, 1.0));
    final fillColor = theme.splashStyle == PutarSplashStyle.samuraiKumo
        ? theme.warning
        : theme.success;

    return Center(
      child: SizedBox(
        width: 200,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                theme.text(PutarCopyKeys.splashPrompt),
                maxLines: 1,
                textAlign: TextAlign.center,
                style: theme.bodySmall.copyWith(
                  fontSize: 13,
                  fontWeight: theme.weightBold,
                  color: theme.ink,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 200,
              height: 16,
              decoration: BoxDecoration(
                color: theme.surface,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: theme.ink,
                  width: theme.borderWidth,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: easedFill.clamp(0.0, 1.0),
                heightFactor: 1.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fillColor,
                    border: Border(
                      right: BorderSide(
                        color: theme.ink,
                        width: theme.borderWidth,
                      ),
                    ),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKucingSplash(BuildContext context, PutarTheme theme) {
    final raySecondary =
        Color.lerp(theme.accentPink, theme.surface, 0.35) ?? theme.splashRayPrimary;

    return Scaffold(
      backgroundColor: theme.accentPink,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AnimatedBuilder(
              animation: _raysController,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _raysController.value * 2 * math.pi,
                  child: child,
                );
              },
              child: RepaintBoundary(
                child: CustomPaint(
                  size: const Size(1200, 1200),
                  painter: _RaysPainter(
                    primaryColor: theme.accentPink,
                    secondaryColor: raySecondary,
                  ),
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _mainController,
            builder: (context, _) {
              final t = _mainController.value;
              if (t >= 0.56 && !_didTriggerKucingMeow) {
                _didTriggerKucingMeow = true;
                SoundService.instance.playMeow(haptic: false);
              }
              return Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _SplashHeartsPainter(
                          progress: t,
                          theme: theme,
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final badgeSize = math.min(
                          244.0,
                          math.min(
                            constraints.maxWidth * 0.64,
                            constraints.maxHeight * 0.36,
                          ),
                        );
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildKucingBadgeSection(t, theme, badgeSize),
                              _buildKucingWordmarkAndTagline(t, theme),
                              _buildKucingPawStrip(t, theme),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildKucingBadgeSection(
    double t,
    PutarTheme theme,
    double badgeSize,
  ) {
    final popProg = (t / 0.24).clamp(0.0, 1.0);
    final popCurve = const Cubic(0.2, 1.3, 0.3, 1.0).transform(popProg);
    final badgeScale = 0.45 + 0.55 * popCurve;
    final badgeOpacity = (t / 0.14).clamp(0.0, 1.0);

    // Kedipan singkat pada awal & akhir splash
    double blinkScaleY = 1.0;
    if (t > 0.28 && t < 0.34) {
      blinkScaleY = 0.12;
    } else if (t > 0.78 && t < 0.84) {
      blinkScaleY = 0.12;
    }

    final bellSwing = math.sin(t * math.pi * 6) * 0.26;
    final expr =
        t >= 0.56 ? MochiExpression.happy : MochiExpression.normal;

    return Transform.scale(
      scale: badgeScale,
      child: Opacity(
        opacity: badgeOpacity,
        child: GestureDetector(
          onTap: () => SoundService.instance.playMeow(),
          child: Semantics(
            label: 'Mochi',
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                color: theme.bg,
                shape: BoxShape.circle,
                border: Border.all(color: theme.ink, width: 4.0),
                boxShadow: [
                  BoxShadow(
                    color: theme.ink,
                    offset: const Offset(0, 8),
                    blurRadius: 0,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: CustomPaint(
                size: Size(badgeSize * 0.84, badgeSize * 0.84),
                painter: MochiPainter.fromTheme(
                  theme,
                  expression: expr,
                  blinkScaleY: blinkScaleY,
                  bellSwingRadians: bellSwing,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKucingWordmarkAndTagline(double t, PutarTheme theme) {
    double textProg = 0.0;
    if (t >= 0.56) {
      textProg = const Cubic(0.2, 1.2, 0.3, 1.0)
          .transform(((t - 0.56) / 0.14).clamp(0.0, 1.0));
    }

    double tagProg = 0.0;
    if (t >= 0.58) {
      tagProg = const Cubic(0.2, 1.2, 0.3, 1.0)
          .transform(((t - 0.58) / 0.14).clamp(0.0, 1.0));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.translate(
          offset: Offset(0, 26.0 * (1.0 - textProg)),
          child: Opacity(
            opacity: textProg.clamp(0.0, 1.0),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'putar jajan',
                style: theme.displayLarge.copyWith(
                  fontSize: 52,
                  color: theme.ink,
                  letterSpacing: -1.0,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Transform.translate(
          offset: Offset(0, 20.0 * (1.0 - tagProg)),
          child: Opacity(
            opacity: tagProg.clamp(0.0, 1.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: theme.surface,
                borderRadius: BorderRadius.circular(theme.chipRadius),
                border: Border.all(color: theme.ink, width: 3.0),
                boxShadow: [
                  BoxShadow(
                    color: theme.ink,
                    offset: theme.smallShadowOffset,
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Text(
                theme.text(PutarCopyKeys.splashTagline),
                textAlign: TextAlign.center,
                style: theme.bodyLargeBold.copyWith(
                  color: theme.ink,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKucingPawStrip(double t, PutarTheme theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 44,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(5, (i) {
              final threshold = 0.14 + (i * 0.13);
              final pawProg = ((t - threshold) / 0.12).clamp(0.0, 1.0);
              final topOffset = i.isEven ? 12.0 : 0.0;
              return Padding(
                padding: EdgeInsets.only(
                  left: i == 0 ? 0 : 12,
                  top: topOffset,
                ),
                child: Opacity(
                  opacity: pawProg,
                  child: Transform.scale(
                    scale: 0.5 + 0.5 * pawProg,
                    child: Transform.rotate(
                      angle: math.pi / 2,
                      child: SizedBox(
                        width: 26,
                        height: 26,
                        child: CustomPaint(
                          painter: PawPainter(
                            fillColor: theme.primary,
                            strokeColor: theme.ink,
                            strokeWidth: 2.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Mochi lagi siap-siap...',
          textAlign: TextAlign.center,
          style: theme.bodyLargeBold.copyWith(
            color: theme.ink,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildWheelSection(double t, PutarTheme theme) {
    // Animasi scale & fade roda wrapper: 0 - 16% (cubic-bezier(.2, 1.2, .3, 1))
    double wheelScale = 1.0;
    double wheelOpacity = 1.0;
    if (t < 0.16) {
      final prog = const Cubic(0.2, 1.2, 0.3, 1.0).transform(t / 0.16);
      wheelScale = 0.4 + (0.6 * prog);
      wheelOpacity = prog.clamp(0.0, 1.0);
    }

    return Transform.scale(
      scale: wheelScale,
      child: Opacity(
        opacity: wheelOpacity,
        child: SizedBox(
          width: 300,
          height: 300,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _SplashWheelPainter(progress: t, theme: theme),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWordmarkAndTagline(double t, PutarTheme theme) {
    // Animasi naik 26px & fade (56% - 70%)
    double textProg = 0.0;
    if (t >= 0.56) {
      textProg = const Cubic(0.2, 1.2, 0.3, 1.0)
          .transform(((t - 0.56) / 0.14).clamp(0.0, 1.0));
    }

    // Tagline tertunda 120ms (di 6000ms = 0.02)
    double tagProg = 0.0;
    if (t >= 0.58) {
      tagProg = const Cubic(0.2, 1.2, 0.3, 1.0)
          .transform(((t - 0.58) / 0.14).clamp(0.0, 1.0));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Wordmark
        Transform.translate(
          offset: Offset(0, 26 * (1.0 - textProg)),
          child: Opacity(
            opacity: textProg.clamp(0.0, 1.0),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'putar jajan',
                  style: theme.displayLarge.copyWith(
                    fontSize: 54,
                    fontWeight: theme.weightExtraBold,
                    color: theme.ink,
                    shadows: [
                      Shadow(
                        offset: theme.smallShadowOffset,
                        color: theme.bg,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Pill Tagline
        Transform.translate(
          offset: Offset(0, 26 * (1.0 - tagProg)),
          child: Opacity(
            opacity: tagProg.clamp(0.0, 1.0),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.surface,
                  borderRadius: BorderRadius.circular(theme.chipRadius),
                  border: Border.all(color: theme.ink, width: theme.borderWidth),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor,
                      offset: theme.smallShadowOffset,
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    theme.text(PutarCopyKeys.splashTagline),
                    maxLines: 1,
                    style: theme.titleMedium.copyWith(
                      fontSize: 15,
                      fontWeight: theme.weightExtraBold,
                      color: theme.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingBar(
    double t,
    PutarTheme theme, {
    bool disableAnimations = false,
  }) {
    // Progress loading bar terisi 0% sampai 85%+ pada 0 sampai 85% timeline
    final barFill = (t / 0.85).clamp(0.0, 1.0);
    final promptText = theme.text(PutarCopyKeys.splashPrompt);
    final isSegmented =
        theme.progressStyle == PutarProgressStyle.segmentedBlocks;

    final Widget promptLabel = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          promptText,
          maxLines: 1,
          style: theme.bodySmall.copyWith(
            fontSize: 13,
            fontWeight: theme.weightBold,
            color: theme.ink,
            letterSpacing: isSegmented ? 1.2 : null,
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isSegmented)
          AnimatedBuilder(
            animation: _raysController,
            builder: (context, child) {
              // Berkedip langkah diskrit ala steps(1) saat tidak reduce motion
              final blinkVisible = disableAnimations ||
                  (_raysController.value * 48).floor().isEven;
              return Opacity(
                opacity: blinkVisible ? 1.0 : 0.25,
                child: child,
              );
            },
            child: promptLabel,
          )
        else
          promptLabel,
        const SizedBox(height: 8),
        Container(
          width: 200,
          height: 16,
          decoration: BoxDecoration(
            color: theme.surface,
            borderRadius: BorderRadius.circular(
              isSegmented ? theme.chipRadius : 9,
            ),
            border: Border.all(color: theme.ink, width: theme.borderWidth),
          ),
          alignment: Alignment.centerLeft,
          child: isSegmented
              ? Row(
                  children: [
                    for (int i = 0; i < 10; i++)
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.all(1.5),
                          color: (i + 1) / 10 <= barFill
                              ? theme.success
                              : Colors.transparent,
                        ),
                      ),
                  ],
                )
              : FractionallySizedBox(
                  widthFactor: barFill,
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.success,
                      border: Border(
                        right: BorderSide(
                          color: theme.ink,
                          width: theme.borderWidth,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Fase animasi `wm` (wordmark/tagline) pada timeline 6s: masuk 56%–70%,
/// tahan 70%–92%, lalu memudar 92%–100%. Nilai [progress] boleh negatif
/// (delay tagline) dan akan dianggap masih di fase awal.
({double opacity, double dy}) _themedWmState(double progress) {
  if (progress <= 0.56) {
    return (opacity: 0.0, dy: 26.0);
  }
  if (progress < 0.70) {
    final eased = const Cubic(0.2, 1.2, 0.3, 1.0)
        .transform((progress - 0.56) / 0.14);
    return (
      opacity: eased.clamp(0.0, 1.0),
      dy: 26.0 * (1.0 - eased),
    );
  }
  if (progress <= 0.92) {
    return (opacity: 1.0, dy: 0.0);
  }
  final eased = const Cubic(0.2, 1.2, 0.3, 1.0)
      .transform(((progress - 0.92) / 0.08).clamp(0.0, 1.0));
  return (opacity: (1.0 - eased).clamp(0.0, 1.0), dy: 0.0);
}

/// Painter 6 hati pastel mengapung naik di latar belakang KSplash.
class _SplashHeartsPainter extends CustomPainter {
  final double progress;
  final PutarTheme theme;

  const _SplashHeartsPainter({
    required this.progress,
    required this.theme,
  });

  static const List<Offset> _baseAnchors = [
    Offset(0.11, 0.82),
    Offset(0.24, 0.34),
    Offset(0.76, 0.24),
    Offset(0.88, 0.68),
    Offset(0.18, 0.58),
    Offset(0.82, 0.44),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      theme.secondary,
      theme.surface,
      theme.accentPurple,
      theme.primary,
      theme.secondary,
      theme.accentMint,
    ];
    final strokePaint = Paint()
      ..color = theme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    for (int i = 0; i < _baseAnchors.length; i++) {
      final anchor = _baseAnchors[i];
      final rise = progress * 0.22;
      final cx = anchor.dx * size.width +
          math.sin(progress * math.pi * 2 + i) * 8.0;
      final cy = (anchor.dy - rise) * size.height;
      final rot = math.sin(progress * math.pi * 2 + i * 0.8) * 0.25;

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(rot);
      canvas.scale(1.15, 1.15);

      canvas.drawPath(
        HeartConfettiPainter.unitHeartPath,
        Paint()
          ..color = colors[i % colors.length]
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(HeartConfettiPainter.unitHeartPath, strokePaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SplashHeartsPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.theme.id != theme.id;
}

/// Painter untuk Sinar Bergantian primaryColor dan secondaryColor tiap 7.5 derajat
class _RaysPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;

  const _RaysPainter({
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const rayAngle = 7.5 * math.pi / 180;

    final paint1 = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;

    final paint2 = Paint()
      ..color = secondaryColor
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 48; i++) {
      final startAngle = i * rayAngle;
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(
          Rect.fromCircle(center: center, radius: radius),
          startAngle,
          rayAngle,
          false,
        )
        ..close();

      canvas.drawPath(path, i.isEven ? paint1 : paint2);
    }
  }

  @override
  bool shouldRepaint(covariant _RaysPainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.secondaryColor != secondaryColor;
}

/// Painter untuk 10 Lingkaran Meletup (viewBox burst keluar 190 unit)
class _BurstingCirclesPainter extends CustomPainter {
  final double progress;
  final PutarTheme theme;

  _BurstingCirclesPainter({
    required this.progress,
    required this.theme,
  });

  // Koordinat offset (bx, by) dan warna dari Splash.dc.html
  static const List<Offset> _offsets = [
    Offset(187, 33),
    Offset(132, 137),
    Offset(26, 188),
    Offset(-89, 168),
    Offset(-171, 83),
    Offset(-187, -33),
    Offset(-132, -137),
    Offset(-26, -188),
    Offset(89, -168),
    Offset(171, -83),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress < 0.54) return;

    // Meletup dari 54% sampai 76% (cubic-bezier(.1,.8,.3,1))
    final burstT = ((progress - 0.54) / 0.22).clamp(0.0, 1.0);
    final curveVal = const Cubic(0.1, 0.8, 0.3, 1.0).transform(burstT);

    double opacity = 1.0;
    if (progress >= 0.58) {
      opacity = (1.0 - ((progress - 0.58) / 0.18)).clamp(0.0, 1.0);
    }

    final center = Offset(size.width / 2, size.height * 0.34);
    final strokePaint = Paint()
      ..color = theme.ink.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    for (int i = 0; i < 10; i++) {
      final target = _offsets[i];
      final currentPos = Offset(
        center.dx + (target.dx * curveVal),
        center.dy + (target.dy * curveVal),
      );

      final fillPaint = Paint()
        ..color = theme.getWheelColor(i).withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      const r = 12.0; // diameter 24
      canvas.drawCircle(currentPos, r, fillPaint);
      canvas.drawCircle(currentPos, r, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstingCirclesPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.theme.id != theme.id;
}

/// Painter utama roda splash: bingkai, 16 lampu berkedip, 8 irisan, mint pop-out, hub, pointer
class _SplashWheelPainter extends CustomPainter {
  final double progress;
  final PutarTheme theme;

  _SplashWheelPainter({
    required this.progress,
    required this.theme,
  });

  static const double wheelCenter = 150.0;
  static const double rimRadius = 130.0;
  static const double sliceRadius = 98.0;

  // Offset masuk tiap irisan (dx, dy) dari Splash.dc.html
  static const List<Offset> sliceEntryOffsets = [
    Offset(65, -157),
    Offset(157, -65),
    Offset(157, 65),
    Offset(65, 157),
    Offset(-65, 157),
    Offset(-157, 65),
    Offset(-157, -65),
    Offset(-65, -157),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = theme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final shadowPaint = Paint()
      ..color = theme.shadowColor
      ..style = PaintingStyle.fill;

    final rimPaint = Paint()
      ..color = theme.bg
      ..style = PaintingStyle.fill;

    // 1. Bingkai Roda: hard shadow (7,7) lalu krim lingkaran r130
    canvas.drawCircle(const Offset(157, 157), rimRadius, shadowPaint);
    canvas.drawCircle(const Offset(150, 150), rimRadius, rimPaint);
    canvas.drawCircle(const Offset(150, 150), rimRadius, strokePaint);

    // 2. 16 Lampu di radius 114: fade in 18% - 28%, blink periode 600ms (360ms di 3600ms)
    _paintBulbs(canvas, progress);

    // 3. Putaran Roda (0 ke 922.5° pada 10% - 54%)
    double wheelAngle = 0.0;
    if (progress >= 0.10) {
      final spinT = ((progress - 0.10) / 0.44).clamp(0.0, 1.0);
      final spinCurve = const Cubic(0.15, 0.7, 0.1, 1.0).transform(spinT);
      wheelAngle = spinCurve * (922.5 * math.pi / 180);
    }

    canvas.save();
    canvas.translate(wheelCenter, wheelCenter);
    canvas.rotate(wheelAngle);
    canvas.translate(-wheelCenter, -wheelCenter);

    // 4. Gambar 8 Irisan Roda
    _paintSlices(canvas, progress, strokePaint);

    // Lingkaran luar irisan r98
    canvas.drawCircle(const Offset(wheelCenter, wheelCenter), sliceRadius, strokePaint);

    canvas.restore(); // pulihkan rotasi wheel

    // 5. Hub tengah: maskot tema (bila ada) atau lingkaran r19 + koin ink r5
    final hubFill = Paint()
      ..color = theme.surface
      ..style = PaintingStyle.fill;
    final hubInnerFill = Paint()
      ..color = theme.ink
      ..style = PaintingStyle.fill;
    final hubMascotPainter = mascotPainterForTheme(
      theme,
      expression: MochiExpression.happy,
    );

    if (hubMascotPainter != null) {
      canvas.drawCircle(const Offset(150, 150), 24, hubFill);
      canvas.drawCircle(const Offset(150, 150), 24, strokePaint);
      canvas.save();
      canvas.translate(150 - 18, 150 - 18);
      hubMascotPainter.paint(canvas, const Size(36, 36));
      canvas.restore();
    } else {
      canvas.drawCircle(const Offset(150, 150), 19, hubFill);
      canvas.drawCircle(const Offset(150, 150), 19, strokePaint);
      canvas.drawCircle(const Offset(150, 150), 5, hubInnerFill);
    }

    // 6. Pointer Tomat di atas (jam 12): jatuh mantul pada 38% - 53%
    _paintPointer(canvas, progress, strokePaint);
  }

  void _paintBulbs(Canvas canvas, double progress) {
    if (progress < 0.18) return;

    double bulbOpacity = 1.0;
    if (progress < 0.28) {
      bulbOpacity = (progress - 0.18) / 0.10;
    }

    // Blink period = 360ms pada 3600ms timeline (setara 600ms pada 6000ms)
    final elapsedMs = progress * 3600;
    final blinkPhase = (elapsedMs % 360) / 360;

    final bulbPaintTomat = Paint()
      ..color = theme.danger.withValues(alpha: bulbOpacity)
      ..style = PaintingStyle.fill;

    final bulbPaintCream = Paint()
      ..color = theme.bg.withValues(alpha: bulbOpacity)
      ..style = PaintingStyle.fill;

    const bulbRadius = 114.0;
    const bulbR = 5.5;

    for (int i = 0; i < 16; i++) {
      final angle = i * (2 * math.pi / 16);
      final cx = wheelCenter + bulbRadius * math.cos(angle);
      final cy = wheelCenter + bulbRadius * math.sin(angle);

      // Genap dan ganjil bergeser setengah periode (180ms)
      final isEven = i.isEven;
      final isTomatPhase = isEven ? (blinkPhase < 0.5) : (blinkPhase >= 0.5);

      canvas.drawCircle(
        Offset(cx, cy),
        bulbR,
        isTomatPhase ? bulbPaintTomat : bulbPaintCream,
      );
    }
  }

  void _paintSlices(Canvas canvas, double progress, Paint strokePaint) {
    const sweepAngle = 45.0 * math.pi / 180;

    for (int i = 0; i < 8; i++) {
      // Jeda 70ms per irisan (di 6000ms = 70/6000 = 0.011667)
      final startDelay = i * (70.0 / 6000.0);
      final sliceT = ((progress - startDelay) / 0.20).clamp(0.0, 1.0);
      final entryCurve = const Cubic(0.2, 1.0, 0.3, 1.0).transform(sliceT);

      // Offset masuk, rotasi 120° ke 0°, scale 0.2 ke 1.0
      final entryOffset = sliceEntryOffsets[i];
      final currentDx = entryOffset.dx * (1.0 - entryCurve);
      final currentDy = entryOffset.dy * (1.0 - entryCurve);
      final currentRot = (120.0 * math.pi / 180) * (1.0 - entryCurve);
      final currentScale = 0.2 + (0.8 * entryCurve);
      final currentOpacity = entryCurve.clamp(0.0, 1.0);

      final startAngle = (-90.0 + (i * 45.0)) * math.pi / 180;

      canvas.save();
      canvas.translate(wheelCenter + currentDx, wheelCenter + currentDy);
      canvas.rotate(currentRot);
      canvas.scale(currentScale, currentScale);
      canvas.translate(-wheelCenter, -wheelCenter);

      // Pergeseran khusus untuk irisan Mint (indeks 3) saat pop-out (56% - 92%)
      if (i == 3) {
        double popFactor = 0.0;
        if (progress >= 0.56 && progress < 0.63) {
          final tPop = (progress - 0.56) / 0.07;
          popFactor = 1.5 * const Cubic(0.2, 1.4, 0.3, 1.0).transform(tPop);
        } else if (progress >= 0.63 && progress < 0.70) {
          final tPop = (progress - 0.63) / 0.07;
          popFactor = 1.5 - (0.5 * tPop); // mendarat ke 1.0x
        } else if (progress >= 0.70 && progress <= 0.92) {
          popFactor = 1.0;
        }

        // 14 unit outward pada sudut irisan Mint (5.4, 12.9)
        canvas.translate(5.4 * popFactor, 12.9 * popFactor);
      }

      final sliceFill = Paint()
        ..color = theme.getWheelColor(i).withValues(alpha: currentOpacity)
        ..style = PaintingStyle.fill;

      final slicePath = Path()
        ..moveTo(wheelCenter, wheelCenter)
        ..arcTo(
          const Rect.fromLTWH(150 - 98, 150 - 98, 196, 196),
          startAngle,
          sweepAngle,
          false,
        )
        ..close();

      canvas.drawPath(slicePath, sliceFill);
      canvas.drawPath(slicePath, strokePaint);

      // Koin ink r7 pada irisan Mint
      if (i == 3) {
        final coinFill = Paint()
          ..color = theme.ink.withValues(alpha: currentOpacity)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(const Offset(173.7, 207.3), 7.0, coinFill);
      }

      canvas.restore();
    }
  }

  void _paintPointer(Canvas canvas, double progress, Paint strokePaint) {
    if (progress < 0.38) return;

    // Pointer jatuh dan mantul pada 38% - 53%
    double pointerY = 0.0;
    double pointerOpacity = 1.0;

    if (progress < 0.47) {
      final tDown = (progress - 0.38) / 0.09;
      final curveDown = const Cubic(0.3, 1.4, 0.4, 1.0).transform(tDown);
      pointerY = -90.0 + (97.0 * curveDown); // -90px ke +7px
      pointerOpacity = tDown.clamp(0.0, 1.0);
    } else if (progress < 0.53) {
      final tBounce = (progress - 0.47) / 0.06;
      pointerY = 7.0 - (7.0 * tBounce); // 7px kembali ke 0
    }

    canvas.save();
    canvas.translate(0, pointerY);

    final pointerFill = Paint()
      ..color = theme.danger.withValues(alpha: pointerOpacity)
      ..style = PaintingStyle.fill;

    final pointerStroke = Paint()
      ..color = theme.ink.withValues(alpha: pointerOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Path pointer: M150 44 L134 14 Q150 0 166 14 Z
    final pointerPath = Path()
      ..moveTo(150, 44)
      ..lineTo(134, 14)
      ..quadraticBezierTo(150, 0, 166, 14)
      ..close();

    canvas.drawPath(pointerPath, pointerFill);
    canvas.drawPath(pointerPath, pointerStroke);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SplashWheelPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.theme.id != theme.id;
}

/// Ledakan 10 lingkaran warna roda untuk splash 5 tema baru.
class _ThemedSplashBurstPainter extends CustomPainter {
  final double progress;
  final PutarTheme theme;

  const _ThemedSplashBurstPainter({
    required this.progress,
    required this.theme,
  });

  static const List<Offset> _offsets = [
    Offset(187, 33),
    Offset(132, 137),
    Offset(26, 188),
    Offset(-89, 168),
    Offset(-171, 83),
    Offset(-187, -33),
    Offset(-132, -137),
    Offset(-26, -188),
    Offset(89, -168),
    Offset(171, -83),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const center = Offset(195, 377);
    const curve = Cubic(0.1, 0.8, 0.3, 1.0);

    for (int i = 0; i < _offsets.length; i++) {
      final delay = (i % 3) * 0.04 / 6.0;
      final local = progress - delay;
      if (local < 0.54 || local >= 0.76) continue;

      final travel = curve.transform(((local - 0.54) / 0.22).clamp(0.0, 1.0));
      final opacity = local < 0.58
          ? curve
              .transform(((local - 0.54) / 0.04).clamp(0.0, 1.0))
              .clamp(0.0, 1.0)
          : (1.0 -
                  curve.transform(((local - 0.58) / 0.18).clamp(0.0, 1.0)))
              .clamp(0.0, 1.0);
      if (opacity <= 0) continue;

      final target = _offsets[i];
      final position = Offset(
        center.dx + target.dx * travel,
        center.dy + target.dy * travel,
      );
      final scale = 0.3 + 0.7 * travel;

      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.scale(scale, scale);
      canvas.drawCircle(
        Offset.zero,
        12.0,
        Paint()
          ..color = theme.getWheelColor(i).withValues(alpha: opacity)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        Offset.zero,
        12.0,
        Paint()
          ..color = theme.ink.withValues(alpha: opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ThemedSplashBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.theme.id != theme.id;
}

/// Roda splash untuk 5 tema baru, mengikuti SVG `.wh`/`.sw`/`.wd`/`.pp`/`.pt`
/// dan keyframes `rg`, `wi`, `sp`, `pp`, `pt`, `bf`, `bk` pada HTML sumber.
class _ThemedSplashWheelPainter extends CustomPainter {
  final double progress;
  final PutarTheme theme;

  const _ThemedSplashWheelPainter({
    required this.progress,
    required this.theme,
  });

  static const double wheelCenter = 150.0;
  static const double rimRadius = 130.0;
  static const double sliceRadius = 98.0;

  static const List<Offset> _sliceEntryOffsets = [
    Offset(65, -157),
    Offset(157, -65),
    Offset(157, 65),
    Offset(65, 157),
    Offset(-65, 157),
    Offset(-157, 65),
    Offset(-157, -65),
    Offset(-65, -157),
  ];

  static const Cubic _wiCurve = Cubic(0.2, 1.0, 0.3, 1.0);
  static const Cubic _ppCurve = Cubic(0.2, 1.4, 0.3, 1.0);
  static const Cubic _ptCurve = Cubic(0.3, 1.4, 0.4, 1.0);
  static const Cubic _spCurve = Cubic(0.15, 0.7, 0.1, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final inkFill = Paint()..color = theme.ink;
    final stroke = Paint()
      ..color = theme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Bayangan keras (157,157) lalu rim krem (150,150) ber-border ink.
    canvas.drawCircle(const Offset(157, 157), rimRadius, inkFill);
    canvas.drawCircle(
      const Offset(wheelCenter, wheelCenter),
      rimRadius,
      Paint()..color = theme.bg,
    );
    canvas.drawCircle(
      const Offset(wheelCenter, wheelCenter),
      rimRadius,
      stroke,
    );

    _paintBulbs(canvas);

    // Rotasi `.sw`: 0–10% diam, 10–54% ke 922.5°, tahan sampai akhir.
    double wheelAngle = 0.0;
    if (progress >= 0.10) {
      if (progress < 0.54) {
        wheelAngle = _spCurve.transform((progress - 0.10) / 0.44) *
            (922.5 * math.pi / 180);
      } else {
        wheelAngle = 922.5 * math.pi / 180;
      }
    }

    canvas.save();
    canvas.translate(wheelCenter, wheelCenter);
    canvas.rotate(wheelAngle);
    canvas.translate(-wheelCenter, -wheelCenter);
    _paintSlices(canvas, stroke);
    canvas.drawCircle(
      const Offset(wheelCenter, wheelCenter),
      sliceRadius,
      stroke,
    );
    canvas.restore();

    // Hub statis: lingkaran surface r19 ber-border ink + titik ink r5.
    canvas.drawCircle(
      const Offset(wheelCenter, wheelCenter),
      19.0,
      Paint()..color = theme.surface,
    );
    canvas.drawCircle(
      const Offset(wheelCenter, wheelCenter),
      19.0,
      stroke,
    );
    canvas.drawCircle(
      const Offset(wheelCenter, wheelCenter),
      5.0,
      inkFill,
    );

    _paintPointer(canvas);
  }

  void _paintBulbs(Canvas canvas) {
    if (progress < 0.18) return;
    double opacity = 1.0;
    if (progress < 0.28) {
      opacity = (progress - 0.18) / 0.10;
    } else if (progress > 0.92) {
      opacity = ((1.0 - progress) / 0.08).clamp(0.0, 1.0);
    }
    if (opacity <= 0) return;

    // `.bl` berkedip steps(1) dengan periode 600ms pada timeline 6s,
    // sehingga setara 10% progress; delay 0/0.3s bergantian per bulb.
    final phase = (progress * 10.0) % 1.0;
    final primaryPaint = Paint()
      ..color = theme.primary.withValues(alpha: opacity);
    final bgPaint = Paint()..color = theme.bg.withValues(alpha: opacity);

    const bulbRadius = 114.0;
    const bulbR = 5.5;
    for (int i = 0; i < 16; i++) {
      final angle = i * (2 * math.pi / 16);
      final center = Offset(
        wheelCenter + bulbRadius * math.cos(angle),
        wheelCenter + bulbRadius * math.sin(angle),
      );
      final isPrimary = i.isEven ? phase < 0.5 : phase >= 0.5;
      canvas.drawCircle(
        center,
        bulbR,
        isPrimary ? primaryPaint : bgPaint,
      );
    }
  }

  Path _slicePath(int index) {
    final startAngle = (-90.0 + index * 45.0) * math.pi / 180;
    const sweepAngle = 45.0 * math.pi / 180;
    return Path()
      ..moveTo(wheelCenter, wheelCenter)
      ..arcTo(
        const Rect.fromLTWH(
          wheelCenter - sliceRadius,
          wheelCenter - sliceRadius,
          sliceRadius * 2,
          sliceRadius * 2,
        ),
        startAngle,
        sweepAngle,
        false,
      )
      ..close();
  }

  double _popFactor() {
    if (progress <= 0.56) return 0.0;
    if (progress < 0.63) {
      return 1.5 * _ppCurve.transform((progress - 0.56) / 0.07);
    }
    if (progress < 0.70) {
      return 1.5 -
          0.5 * _ppCurve.transform((progress - 0.63) / 0.07);
    }
    if (progress <= 0.92) return 1.0;
    return (1.0 -
            _ppCurve.transform(((progress - 0.92) / 0.08).clamp(0.0, 1.0)))
        .clamp(0.0, 1.0);
  }

  void _paintSlices(Canvas canvas, Paint baseStroke) {
    final popFactor = _popFactor();
    final popDx = 5.4 * popFactor;
    final popDy = 12.9 * popFactor;

    for (int i = 0; i < 8; i++) {
      final path = _slicePath(i);
      final delay = i * (0.07 / 6.0);
      final entry = ((progress - delay) / 0.20).clamp(0.0, 1.0);
      final eased = _wiCurve.transform(entry);
      final fade = progress <= 0.90
          ? 1.0
          : (1.0 -
                  _wiCurve.transform(((progress - 0.90) / 0.10).clamp(0.0, 1.0)))
              .clamp(0.0, 1.0);
      final opacity = (eased * fade).clamp(0.0, 1.0);
      if (opacity <= 0) continue;

      final origin = path.getBounds().center;
      final entryOffset = _sliceEntryOffsets[i];
      final dx = entryOffset.dx * (1.0 - eased);
      final dy = entryOffset.dy * (1.0 - eased);
      final rotation = 120.0 * math.pi / 180 * (1.0 - eased);
      final scale = 0.2 + 0.8 * eased;

      if (i == 3) {
        canvas.save();
        canvas.translate(popDx, popDy);
      }

      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      canvas.translate(dx, dy);
      canvas.rotate(rotation);
      canvas.scale(scale, scale);
      canvas.translate(-origin.dx, -origin.dy);
      canvas.drawPath(
        path,
        Paint()
          ..color = theme.getWheelColor(i).withValues(alpha: opacity)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = theme.ink.withValues(alpha: opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();

      if (i == 3) {
        // Koin ink berada di dalam grup `.pp`, tetapi tidak ikut animasi
        // masuk milik path `.wd` (sesuai SVG HTML).
        canvas.drawCircle(
          const Offset(173.7, 207.3),
          7.0,
          Paint()..color = theme.ink,
        );
        canvas.restore();
      }
    }
  }

  void _paintPointer(Canvas canvas) {
    if (progress <= 0.38) return;

    double dy = 0.0;
    double opacity = 1.0;
    if (progress < 0.47) {
      final eased = _ptCurve.transform((progress - 0.38) / 0.09);
      dy = -90.0 + 97.0 * eased;
      opacity = eased.clamp(0.0, 1.0);
    } else if (progress < 0.53) {
      final eased = _ptCurve.transform((progress - 0.47) / 0.06);
      dy = 7.0 - 7.0 * eased;
    } else if (progress > 0.92) {
      final eased = _ptCurve
          .transform(((progress - 0.92) / 0.08).clamp(0.0, 1.0));
      opacity = (1.0 - eased).clamp(0.0, 1.0);
    }
    if (opacity <= 0) return;

    final pointerPath = Path()
      ..moveTo(150, 44)
      ..lineTo(134, 14)
      ..quadraticBezierTo(150, 0, 166, 14)
      ..close();

    canvas.save();
    canvas.translate(0, dy);
    canvas.drawPath(
      pointerPath,
      Paint()
        ..color = theme.primary.withValues(alpha: opacity)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      pointerPath,
      Paint()
        ..color = theme.ink.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ThemedSplashWheelPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.theme.id != theme.id;
}
