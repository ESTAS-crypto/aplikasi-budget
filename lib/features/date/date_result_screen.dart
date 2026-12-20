import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/putar_theme.dart';
import '../../core/widgets/sticker_card.dart';
import '../../core/widgets/sticker_button.dart';
import '../../core/widgets/themed_decorations.dart';
import '../../core/painters/sticker_icons.dart';
import '../../core/painters/theme_celebration_painter.dart';
import '../../core/painters/theme_mascot_painter.dart';
import '../../core/utils/rupiah_formatter.dart';
import '../../core/utils/sound_service.dart';
import '../../data/database.dart';
import '../../data/database_provider.dart';

class DateResultScreen extends ConsumerStatefulWidget {
  final int dateId;

  const DateResultScreen({super.key, required this.dateId});

  @override
  ConsumerState<DateResultScreen> createState() => _DateResultScreenState();
}

class _DateResultScreenState extends ConsumerState<DateResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _stampController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  DateRecord? _dateRecord;
  List<DateItemRecord> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _stampController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // Stempel masuk dari skala 2.4 ke 1.0 (mantul sedikit)
    _scaleAnimation = Tween<double>(begin: 2.4, end: 1.0).animate(
      CurvedAnimation(parent: _stampController, curve: Curves.easeOutBack),
    );

    // Rotasi dari -25 derajat lalu mendarat di -6 derajat
    _rotationAnimation = Tween<double>(
      begin: -25.0 * math.pi / 180,
      end: -6.0 * math.pi / 180,
    ).animate(
      CurvedAnimation(parent: _stampController, curve: Curves.easeOutCubic),
    );

    _loadDateData();
  }

  Future<void> _loadDateData() async {
    final db = ref.read(databaseProvider);
    final date = await db.getDateById(widget.dateId);
    final items = await db.getItemsForDate(widget.dateId);

    if (mounted) {
      final totalSpent = items.fold(0, (sum, i) => sum + i.price);
      final isPassed = date != null && totalSpent <= date.budget;

      setState(() {
        _dateRecord = date;
        _items = items;
        _loading = false;
      });
      _stampController.forward();

      if (isPassed) {
        SoundService.instance.play(Sfx.winLolos);
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
    }
  }

  @override
  void dispose() {
    _stampController.dispose();
    super.dispose();
  }

  void _shareResult(bool isPassed, int savedOrExceeded) {
    SoundService.instance.play(Sfx.uiTap);
    final statusText = isPassed
        ? 'Lolos budget! Hemat ${RupiahFormatter.format(savedOrExceeded)}'
        : 'Budget lewat ${RupiahFormatter.format(savedOrExceeded)}';
    SharePlus.instance.share(
      ShareParams(
        text: 'Ngedate malam ini pakai Putar Jajan: $statusText!\nYuk tentukan budget jajan ngedate kamu dengan putar permainan!',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    if (_loading || _dateRecord == null) {
      return PutarScaffold(
        backgroundColor: t.bg,
        body: Center(child: CircularProgressIndicator(color: t.ink)),
      );
    }

    final totalSpent = _items.fold(0, (sum, i) => sum + i.price);
    final isPassed = totalSpent <= _dateRecord!.budget;
    final diff = (_dateRecord!.budget - totalSpent).abs();
    final compactScaleDown = MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(1.0) > 1.05;

    Widget maybeScaleDown(Widget textWidget) => compactScaleDown
        ? FittedBox(fit: BoxFit.scaleDown, child: textWidget)
        : textWidget;

    final bgColor = isPassed
        ? (t.celebration == PutarCelebrationStyle.hearts
            ? t.accentPink
            : t.resultPassBackground)
        : (t.mascot != null ? t.softDangerBg : t.danger);

    return PutarScaffold(
      backgroundColor: bgColor,
      watermarkSlot: isPassed ? PutarWatermarkKeys.pass : PutarWatermarkKeys.fail,
      body: Stack(
        children: [
          // Efek perayaan saat Lolos sesuai tema
          if (isPassed)
            const Positioned.fill(
              child: IgnorePointer(
                child: ThemeCelebrationField(particleCount: 50),
              ),
            ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),

                  // Stempel Matahari / Maskot Tema Lolos atau Lewat
                  ThemeResultHero(
                    isPassed: isPassed,
                    mascotSize: 170,
                    progressAnimation: _stampController,
                    scaleAnimation: _scaleAnimation,
                    rotationAnimation: _rotationAnimation,
                    fallbackBadge: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        color: t.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(color: t.ink, width: 4.5),
                        boxShadow: [
                          BoxShadow(
                            color: t.ink,
                            offset: const Offset(5, 5),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: 72,
                        height: 72,
                        child: CustomPaint(
                          painter: isPassed
                              ? CustomCheckIconPainter(
                                  color: t.ink,
                                  strokeWidth: 5.5,
                                )
                              : CustomCloseIconPainter(
                                  color: t.ink,
                                  strokeWidth: 5.5,
                                ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Teks status lolos / lewat bertema
                  Text(
                    isPassed
                        ? t.text(PutarCopyKeys.resultPassTitle)
                        : t.resultFailUsesAmount
                            ? t.text(
                                PutarCopyKeys.resultFailTitle,
                                params: {
                                  'amount': RupiahFormatter.format(diff)
                                      .replaceFirst('Rp', ''),
                                },
                              )
                            : t.text(PutarCopyKeys.budgetOverShort),
                    style: t.displayLarge.copyWith(
                      fontSize: 38,
                      color: t.ink,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  // Label penghematan bertema
                  Text(
                    isPassed
                        ? t.text(PutarCopyKeys.resultSavingsLabel)
                        : 'Melebihi budget',
                    textAlign: TextAlign.center,
                    style: t.bodyLargeBold.copyWith(
                      color: t.ink.withValues(alpha: 0.85),
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Angka besar RpX
                  maybeScaleDown(
                    Text(
                      RupiahFormatter.format(diff),
                      style: t.displayLarge.copyWith(
                        fontSize: 44,
                        color: t.ink,
                        letterSpacing: -1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Kartu Ringkasan 3 Kolom (Budget, Terpakai, Jajan)
                  StickerCard(
                    backgroundColor: t.surface.withValues(alpha: 0.92),
                    borderRadius: t.cardRadius,
                    borderWidth: t.heroBorderWidth,
                    doubleFrameInArcade: true,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Kolom 1: Budget
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Budget',
                                style: t.bodySmall.copyWith(
                                  color: t.textSecondary,
                                  fontWeight: t.weightBold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              maybeScaleDown(
                                Text(
                                  RupiahFormatter.format(_dateRecord!.budget),
                                  style: t.bodyLargeBold.copyWith(
                                    fontSize: 15,
                                    color: t.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(width: 2.5, height: 38, color: t.ink),
                        // Kolom 2: Terpakai
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Terpakai',
                                style: t.bodySmall.copyWith(
                                  color: t.textSecondary,
                                  fontWeight: t.weightBold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              maybeScaleDown(
                                Text(
                                  RupiahFormatter.format(totalSpent),
                                  style: t.bodyLargeBold.copyWith(
                                    fontSize: 15,
                                    color: t.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(width: 2.5, height: 38, color: t.ink),
                        // Kolom 3: Jajan
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Jajan',
                                style: t.bodySmall.copyWith(
                                  color: t.textSecondary,
                                  fontWeight: t.weightBold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              maybeScaleDown(
                                Text(
                                  '${_items.length} item',
                                  style: t.bodyLargeBold.copyWith(
                                    fontSize: 15,
                                    color: t.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Tombol "Bagikan hasil" bertema
                  StickerButton.large(
                    text: t.text(PutarCopyKeys.resultShareButton),
                    backgroundColor: t.secondary,
                    textColor: t.textOn(t.secondary),
                    onPressed: () => _shareResult(isPassed, diff),
                  ),
                  const SizedBox(height: 16),

                  // Tombol teks "Putar lagi minggu depan" (footer tema)
                  GestureDetector(
                    onTap: () {
                      SoundService.instance.play(Sfx.uiTap);
                      context.go('/');
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        isPassed
                            ? t.text(PutarCopyKeys.resultFooter)
                            : t.text(PutarCopyKeys.resultFailFooter),
                        textAlign: t.resultFailUsesAmount
                            ? TextAlign.center
                            : null,
                        style: t.bodyLargeBold.copyWith(
                          color: t.ink,
                          fontSize: 16,
                          decoration: TextDecoration.underline,
                          decorationColor: t.ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
