import 'package:flutter/material.dart';
import '../theme/putar_theme.dart';

/// Bar progres budget yang menyesuaikan gaya visual tema:
/// - `PutarProgressStyle.smooth`: bar halus dengan border ink
/// - `PutarProgressStyle.segmentedBlocks`: segmen blok 10dp berjarak celah 3dp (Arcade Retro)
class ThemedProgressBar extends StatelessWidget {
  final double progress;
  final Color fillColor;
  final double height;
  final double? borderRadius;
  final double? borderWidth;
  final Color? borderColor;
  final bool showFillRightBorder;

  const ThemedProgressBar({
    super.key,
    required this.progress,
    required this.fillColor,
    this.height = 20.0,
    this.borderRadius,
    this.borderWidth,
    this.borderColor,
    this.showFillRightBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    final clamped = progress.clamp(0.0, 1.0);
    final effectiveBorderWidth = borderWidth ?? t.borderWidth;
    final effectiveBorderColor = borderColor ?? t.ink;
    final effectiveRadius =
        borderRadius ?? (t.progressStyle == PutarProgressStyle.segmentedBlocks ? t.cardRadius : 10.0);

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(effectiveRadius),
        border: Border.all(
          color: effectiveBorderColor,
          width: effectiveBorderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: t.progressStyle == PutarProgressStyle.segmentedBlocks
          ? LayoutBuilder(
              builder: (context, constraints) {
                final fillWidth = constraints.maxWidth * clamped;
                if (fillWidth <= 0) return const SizedBox.shrink();
                return Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: fillWidth,
                    height: double.infinity,
                    child: CustomPaint(
                      painter: _SegmentedBlocksPainter(
                        fillColor: fillColor,
                        gapColor: t.surface,
                        borderColor: effectiveBorderColor,
                        showRightBorder: showFillRightBorder,
                      ),
                    ),
                  ),
                );
              },
            )
          : FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: clamped,
              child: Container(
                decoration: BoxDecoration(
                  color: fillColor,
                  border: showFillRightBorder && clamped > 0 && clamped < 1
                      ? Border(
                          right: BorderSide(
                            color: effectiveBorderColor,
                            width: effectiveBorderWidth,
                          ),
                        )
                      : null,
                ),
              ),
            ),
    );
  }
}

class _SegmentedBlocksPainter extends CustomPainter {
  final Color fillColor;
  final Color gapColor;
  final Color borderColor;
  final bool showRightBorder;

  const _SegmentedBlocksPainter({
    required this.fillColor,
    required this.gapColor,
    required this.borderColor,
    required this.showRightBorder,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    canvas.drawRect(Offset.zero & size, Paint()..color = gapColor);

    const blockWidth = 10.0;
    const gapWidth = 3.0;
    const stride = blockWidth + gapWidth;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    for (double x = 0; x < size.width; x += stride) {
      final w = (x + blockWidth <= size.width) ? blockWidth : (size.width - x);
      if (w > 0) {
        canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), fillPaint);
      }
    }

    if (showRightBorder && size.width >= 2.0) {
      canvas.drawRect(
        Rect.fromLTWH(size.width - 2.0, 0, 2.0, size.height),
        Paint()..color = borderColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentedBlocksPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.gapColor != gapColor ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.showRightBorder != showRightBorder;
}
