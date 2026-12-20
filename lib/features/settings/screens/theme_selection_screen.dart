import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/painters/sticker_icons.dart';
import '../../../core/theme/putar_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/utils/sound_service.dart';
import '../../../core/widgets/in_app_toast.dart';
import '../../../core/widgets/sticker_button.dart';
import '../../../core/widgets/themed_decorations.dart';
import '../widgets/theme_preview_painters.dart';

/// Layar 22: Pilih Tema Aplikasi (`Tema1.dc.html`).
/// Menampilkan daftar tema dari `PutarTheme.allThemes` dengan pratinjau token masing-masing,
/// daftar aspek yang ikut berubah, dan tombol aksi "Pakai `<Nama Tema>`" secara langsung.
class ThemeSelectionScreen extends ConsumerStatefulWidget {
  const ThemeSelectionScreen({super.key});

  @override
  ConsumerState<ThemeSelectionScreen> createState() =>
      _ThemeSelectionScreenState();
}

class _ThemeSelectionScreenState extends ConsumerState<ThemeSelectionScreen> {
  String? _selectedId;
  Offset? _lastTapOrigin;

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    final activeTheme = ref.watch(themeControllerProvider);
    final selectedTheme = PutarTheme.byId(_selectedId ?? activeTheme.id);

    ref.listen<PutarTheme>(themeControllerProvider, (prev, next) {
      if (prev?.id != next.id && mounted) {
        setState(() => _selectedId = next.id);
      }
    });

    const changeItems = <String>[
      'Warna dan roda',
      'Maskot tema',
      'Logo dan ikon',
      'Splash screen',
    ];

    final sw = MediaQuery.sizeOf(context).width;
    final themes = PutarTheme.allThemes;
    final totalGridSlots = themes.length + (themes.length.isOdd ? 1 : 0);
    final gridGap = sw < 350 ? 10.0 : 12.0;

    return PutarScaffold(
      backgroundColor: t.bg,
      watermarkSlot: PutarWatermarkKeys.settings,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  sw < 350 ? 16 : 24,
                  sw < 350 ? 18 : 24,
                  sw < 350 ? 16 : 24,
                  16,
                ),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Header: Tombol Kembali + "Tema aplikasi"
                    Row(
                      children: [
                        Semantics(
                          button: true,
                          label: 'Kembali',
                          child: GestureDetector(
                            onTap: () {
                              SoundService.instance.play(Sfx.uiTap);
                              if (GoRouter.maybeOf(context) != null &&
                                  context.canPop()) {
                                context.pop();
                              } else {
                                Navigator.of(context).maybePop();
                              }
                            },
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: t.surface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: t.ink,
                                  width: t.borderWidth,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: t.shadowColor,
                                    offset: t.smallShadowOffset,
                                    blurRadius: 0,
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: CustomPaint(
                                size: const Size(22, 22),
                                painter: CustomBackIconPainter(
                                  color: t.ink,
                                  strokeWidth: t.borderWidth,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Tema aplikasi',
                            style: t.displayMedium.copyWith(
                              fontSize: 26,
                              fontWeight: t.weightExtraBold,
                              color: t.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Ganti suasana. Semua fitur tetap sama.',
                      style: t.bodyMedium.copyWith(
                        fontSize: 14,
                        fontWeight: t.weightMedium,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2. Grid 2 Kolom Pratinjau Tema Generik (dibangun dinamis dari registry)
                    for (int i = 0; i < totalGridSlots; i += 2) ...[
                      if (i > 0) SizedBox(height: gridGap + 2),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _ThemeOptionCard(
                                themeOption: themes[i],
                                isActive: themes[i].id == activeTheme.id,
                                isSelected: themes[i].id == selectedTheme.id,
                                onTap: () {
                                  SoundService.instance.play(Sfx.uiTap);
                                  setState(() {
                                    _selectedId = themes[i].id;
                                  });
                                },
                              ),
                            ),
                            SizedBox(width: gridGap),
                            Expanded(
                              child: i + 1 < themes.length
                                  ? _ThemeOptionCard(
                                      themeOption: themes[i + 1],
                                      isActive:
                                          themes[i + 1].id == activeTheme.id,
                                      isSelected:
                                          themes[i + 1].id == selectedTheme.id,
                                      onTap: () {
                                        SoundService.instance.play(Sfx.uiTap);
                                        setState(() {
                                          _selectedId = themes[i + 1].id;
                                        });
                                      },
                                    )
                                  : _UpcomingThemePlaceholderCard(theme: t),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),

                    // 3. Bagian "Yang ikut berubah" (grid 2x2 bebas overflow pada 320dp + 1.3x)
                    Text(
                      'Yang ikut berubah',
                      style: t.titleMedium.copyWith(
                        fontSize: 16,
                        fontWeight: t.weightExtraBold,
                        color: t.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _ChangeFeatureItem(
                            label: changeItems[0],
                            ink: t.ink,
                            style: t.bodyMedium.copyWith(
                              fontSize: 14,
                              fontWeight: t.weightBold,
                              color: t.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ChangeFeatureItem(
                            label: changeItems[1],
                            ink: t.ink,
                            style: t.bodyMedium.copyWith(
                              fontSize: 14,
                              fontWeight: t.weightBold,
                              color: t.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _ChangeFeatureItem(
                            label: changeItems[2],
                            ink: t.ink,
                            style: t.bodyMedium.copyWith(
                              fontSize: 14,
                              fontWeight: t.weightBold,
                              color: t.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ChangeFeatureItem(
                            label: changeItems[3],
                            ink: t.ink,
                            style: t.bodyMedium.copyWith(
                              fontSize: 14,
                              fontWeight: t.weightBold,
                              color: t.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 4. Tombol Terapkan Tema di Bawah
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Listener(
                    behavior: HitTestBehavior.translucent,
                    onPointerDown: (event) => _lastTapOrigin = event.position,
                    child: StickerButton.large(
                      key: const ValueKey('apply_selected_theme_button'),
                      text: 'Pakai ${selectedTheme.displayName}',
                      backgroundColor: selectedTheme.primary,
                      borderColor: t.ink,
                      shadowColor: t.shadowColor,
                      onPressed: () async {
                        await ref
                            .read(themeControllerProvider.notifier)
                            .setTheme(selectedTheme, origin: _lastTapOrigin);
                        if (!context.mounted) return;
                        SoundService.instance.play(Sfx.uiTap);
                        InAppToast.show(
                          context,
                          message:
                              'Tema ${selectedTheme.displayName} sekarang dipakai.',
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Bisa diganti kapan saja di Pengaturan.',
                    textAlign: TextAlign.center,
                    style: t.bodySmall.copyWith(
                      fontSize: 12,
                      fontWeight: t.weightSemiBold,
                      color: t.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOptionCard extends StatelessWidget {
  final PutarTheme themeOption;
  final bool isActive;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOptionCard({
    required this.themeOption,
    required this.isActive,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.sizeOf(context).width;
    final compact = sw < 350;
    final previewSize = compact ? 40.0 : 48.0;
    final option = themeOption;
    final swatches = <Color>[
      option.primary,
      option.secondary,
      option.success,
      option.accentPurple,
    ];

    final cardBg = isSelected ? option.selectedCardBg : option.surface;
    final borderWidth =
        isSelected ? option.heroBorderWidth + 0.5 : option.borderWidth;
    final shadowColor = isSelected && option.mascot != null
        ? option.primary
        : option.shadowColor;
    final badgeText = isActive ? 'Dipakai' : option.badgeLabel;
    final badgeColor = isActive ? option.bg : option.secondary;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final animDuration =
        disableAnimations ? Duration.zero : const Duration(milliseconds: 420);

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: 'Tema ${option.displayName}, ${option.subtitle}'
          '${isActive ? ', sedang dipakai' : ''}',
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: AnimatedContainer(
                  duration: animDuration,
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(option.cardRadius),
                    border: Border.all(
                      color: option.ink,
                      width: borderWidth,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: shadowColor,
                        offset: isSelected
                            ? option.standardShadowOffset
                            : option.smallShadowOffset,
                        blurRadius: 0,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(compact ? 10 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            ThemePreviewThumbnail(
                              themeOption: option,
                              size: previewSize,
                              animate: option.mascot != null,
                            ),
                            SizedBox(width: compact ? 6 : 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    option.displayName,
                                    maxLines: 2,
                                    softWrap: true,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: option.fontFamily,
                                      fontSize: compact ? 12.0 : 14.0,
                                      height: 1.15,
                                      fontWeight: option.weightExtraBold,
                                      color: option.ink,
                                    ),
                                  ),
                                  if (badgeText != null) ...[
                                    const SizedBox(height: 4),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Container(
                                        key: ValueKey(
                                          'badge_${option.id}_$badgeText',
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: badgeColor,
                                          borderRadius: BorderRadius.circular(
                                            option.chipRadius,
                                          ),
                                          border: Border.all(
                                            color: option.ink,
                                            width: 2.0,
                                          ),
                                        ),
                                        child: Text(
                                          badgeText,
                                          style: TextStyle(
                                            fontFamily: option.fontFamily,
                                            fontSize: 10,
                                            fontWeight: option.weightExtraBold,
                                            color: option.ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          option.subtitle,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: option.fontFamily,
                            fontSize: compact ? 10.5 : 11.5,
                            height: 1.25,
                            fontWeight: option.weightMedium,
                            color: option.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: [
                          for (final swatch in swatches)
                            Container(
                              width: compact ? 13 : 14,
                              height: compact ? 13 : 14,
                              decoration: BoxDecoration(
                                color: swatch,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: option.ink,
                                  width: 2.0,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: -6,
                top: -8,
                child: ExcludeSemantics(
                  child: AnimatedSwitcher(
                    duration: animDuration,
                    switchInCurve: Curves.linear,
                    switchOutCurve: Curves.linear,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeInOut,
                      ),
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.72, end: 1.0)
                            .chain(CurveTween(curve: Curves.easeOutBack))
                            .animate(animation),
                        child: child,
                      ),
                    ),
                    child: isSelected
                        ? Container(
                            key: ValueKey('theme_selected_check_${option.id}'),
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: option.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: option.ink,
                                width: option.subtleBorderWidth,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: CustomPaint(
                              size: const Size(14, 14),
                              painter: CustomCheckIconPainter(
                                color: option.ink,
                                strokeWidth: 3.0,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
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

class _UpcomingThemePlaceholderCard extends StatelessWidget {
  final PutarTheme theme;

  const _UpcomingThemePlaceholderCard({required this.theme});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: theme.ink,
        radius: theme.cardRadius,
        strokeWidth: theme.subtleBorderWidth,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 112),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Center(
            child: Text(
              'Tema lain menyusul',
              textAlign: TextAlign.center,
              style: theme.bodySmall.copyWith(
                fontSize: 12,
                fontWeight: theme.weightBold,
                color: theme.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        inset,
        inset,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const dashLength = 7.0;
    const gapLength = 5.0;
    for (final ui.PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth;
}

class _ChangeFeatureItem extends StatelessWidget {
  final String label;
  final Color ink;
  final TextStyle style;

  const _ChangeFeatureItem({
    required this.label,
    required this.ink,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ExcludeSemantics(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CustomPaint(
              painter: CustomCheckIconPainter(
                color: ink,
                strokeWidth: 3.0,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: style,
          ),
        ),
      ],
    );
  }
}
