import 'package:flutter/material.dart';
import '../theme/putar_theme.dart';

/// Kartu neo-brutalist dengan border tebal, bayangan keras tanpa blur,
/// serta dekorasi garis jahitan putus-putus dalam (Warung Senja) atau bingkai ganda (Arcade Retro).
class StickerCard extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? shadowColor;
  final double? borderWidth;
  final double? borderRadius;
  final Offset? shadowOffset;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool isHero;
  final bool doubleFrameInArcade;
  final bool samuraiOutline;
  final VoidCallback? onTap;

  const StickerCard({
    super.key,
    required this.child,
    this.backgroundColor,
    this.borderColor,
    this.shadowColor,
    this.borderWidth,
    this.borderRadius,
    this.shadowOffset,
    this.padding = const EdgeInsets.all(16.0),
    this.margin,
    this.isHero = false,
    this.doubleFrameInArcade = false,
    this.samuraiOutline = false,
    this.onTap,
  });

  /// Factory untuk kartu hero
  factory StickerCard.hero({
    Key? key,
    required Widget child,
    Color? backgroundColor,
    Color? borderColor,
    Color? shadowColor,
    EdgeInsetsGeometry? padding = const EdgeInsets.all(20.0),
    EdgeInsetsGeometry? margin,
    bool doubleFrameInArcade = false,
    VoidCallback? onTap,
  }) {
    return StickerCard(
      key: key,
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      shadowColor: shadowColor,
      padding: padding,
      margin: margin,
      isHero: true,
      doubleFrameInArcade: doubleFrameInArcade,
      onTap: onTap,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    final effectiveBg =
        backgroundColor ?? (isHero ? t.warning : t.surface);
    final effectiveBorder = borderColor ?? t.borderColor;
    final effectiveShadowColor = shadowColor ?? t.shadowColor;
    final effectiveRadius = borderRadius ?? t.cardRadius;
    final effectiveShadow = shadowOffset ??
        (isHero ? t.heroShadowOffset : t.standardShadowOffset);
    final effectiveBorderWidth = borderWidth ??
        (isHero ? t.heroBorderWidth : t.borderWidth);

    final showDashedStitch = t.cardDecor == PutarCardDecor.dashedInnerStitch;
    final showDoubleFrame =
        doubleFrameInArcade && t.cardDecor == PutarCardDecor.doubleFrame;
    final showGoldDotted = t.cardDecor == PutarCardDecor.goldDottedFrame;
    final showCandyGloss = t.cardDecor == PutarCardDecor.candyGloss;
    final showSamuraiOutline =
        samuraiOutline && t.cardDecor == PutarCardDecor.samuraiHard;

    final shadows = <BoxShadow>[
      BoxShadow(
        color: effectiveShadowColor,
        offset: effectiveShadow,
        blurRadius: 0,
        spreadRadius: 0,
      ),
    ];
    if (showCandyGloss && t.glowColor != null) {
      shadows.add(
        BoxShadow(
          color: t.glowColor!,
          offset: t.glowOffset,
          blurRadius: t.glowBlurRadius,
        ),
      );
    }

    Widget cardBody = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: BorderRadius.circular(effectiveRadius),
        border: Border.all(
          color: effectiveBorder,
          width: effectiveBorderWidth,
        ),
        boxShadow: shadows,
      ),
      child: child,
    );

    if (showDashedStitch ||
        showDoubleFrame ||
        showGoldDotted ||
        showCandyGloss ||
        showSamuraiOutline) {
      cardBody = CustomPaint(
        foregroundPainter: _CardDecorForegroundPainter(
          cardDecor: t.cardDecor,
          radius: effectiveRadius,
          stitchColor: t.cardDecorAccent ?? t.accentOrange,
          borderColor: effectiveBorder,
          enableDoubleFrame: showDoubleFrame,
          borderWidth: effectiveBorderWidth,
          highlightColor: showCandyGloss ? t.buttonHighlightColor : null,
          showSamuraiOutline: showSamuraiOutline,
          samuraiOutlineColor: t.danger,
        ),
        child: cardBody,
      );
    }

    if (onTap != null) {
      cardBody = GestureDetector(
        onTap: onTap,
        child: cardBody,
      );
    }

    if (margin != null) {
      cardBody = Padding(
        padding: margin!,
        child: cardBody,
      );
    }

    return cardBody;
  }
}

class _CardDecorForegroundPainter extends CustomPainter {
  final PutarCardDecor cardDecor;
  final double radius;
  final Color stitchColor;
  final Color borderColor;
  final bool enableDoubleFrame;
  final double borderWidth;
  final Color? highlightColor;
  final bool showSamuraiOutline;
  final Color samuraiOutlineColor;

  const _CardDecorForegroundPainter({
    required this.cardDecor,
    required this.radius,
    required this.stitchColor,
    required this.borderColor,
    required this.enableDoubleFrame,
    this.borderWidth = 3.0,
    this.highlightColor,
    this.showSamuraiOutline = false,
    this.samuraiOutlineColor = const Color(0xFFE0243B),
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 16 || size.height <= 16) return;

    if (cardDecor == PutarCardDecor.dashedInnerStitch) {
      const inset = 6.0;
      final innerRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          inset,
          inset,
          size.width - inset * 2,
          size.height - inset * 2,
        ),
        Radius.circular((radius - inset).clamp(2.0, 999.0)),
      );
      final paint = Paint()
        ..color = stitchColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;

      final fullPath = Path()..addRRect(innerRect);
      const dashLen = 6.0;
      const gapLen = 4.5;
      for (final metric in fullPath.computeMetrics()) {
        double distance = 0.0;
        while (distance < metric.length) {
          final end = (distance + dashLen).clamp(0.0, metric.length);
          canvas.drawPath(metric.extractPath(distance, end), paint);
          distance += dashLen + gapLen;
        }
      }
      return;
    }

    if (cardDecor == PutarCardDecor.goldDottedFrame) {
      const inset = 6.0;
      final innerRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          inset,
          inset,
          size.width - inset * 2,
          size.height - inset * 2,
        ),
        Radius.circular((radius - inset).clamp(2.0, 999.0)),
      );
      final paint = Paint()
        ..color = stitchColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      final fullPath = Path()..addRRect(innerRect);
      const dashLen = 1.2;
      const gapLen = 4.0;
      for (final metric in fullPath.computeMetrics()) {
        double distance = 0.0;
        while (distance < metric.length) {
          final end = (distance + dashLen).clamp(0.0, metric.length);
          canvas.drawPath(metric.extractPath(distance, end), paint);
          distance += dashLen + gapLen;
        }
      }
      return;
    }

    if (cardDecor == PutarCardDecor.candyGloss) {
      final color = highlightColor;
      if (color == null) return;
      final inset = borderWidth;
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
        Rect.fromLTWH(inner.left, inner.top, inner.width, 3.0),
        Paint()..color = color,
      );
      canvas.restore();
      return;
    }

    if (showSamuraiOutline &&
        cardDecor == PutarCardDecor.samuraiHard) {
      const offset = 3.0;
      final outerRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          -offset,
          -offset,
          size.width + offset * 2,
          size.height + offset * 2,
        ),
        Radius.circular(radius + offset),
      );
      canvas.drawRRect(
        outerRect,
        Paint()
          ..color = samuraiOutlineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      return;
    }

    if (enableDoubleFrame && cardDecor == PutarCardDecor.doubleFrame) {
      const offset = 3.0;
      final outerRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          -offset,
          -offset,
          size.width + offset * 2,
          size.height + offset * 2,
        ),
        Radius.circular(radius + 2.0),
      );
      canvas.drawRRect(
        outerRect,
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CardDecorForegroundPainter oldDelegate) =>
      oldDelegate.cardDecor != cardDecor ||
      oldDelegate.radius != radius ||
      oldDelegate.stitchColor != stitchColor ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.enableDoubleFrame != enableDoubleFrame ||
      oldDelegate.borderWidth != borderWidth ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.showSamuraiOutline != showSamuraiOutline ||
      oldDelegate.samuraiOutlineColor != samuraiOutlineColor;
}
