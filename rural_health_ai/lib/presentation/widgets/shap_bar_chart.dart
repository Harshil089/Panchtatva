import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../ml/xai_engine.dart';

class ShapBarChart extends StatefulWidget {
  const ShapBarChart({
    required this.items,
    super.key,
  });

  final List<FeatureImportance> items;

  @override
  State<ShapBarChart> createState() => _ShapBarChartState();
}

class _ShapBarChartState extends State<ShapBarChart> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items.take(5).toList();
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Column(
          children: items
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${item.name}: ${(item.score * 100).toStringAsFixed(1)}% contribution',
                          ),
                        ),
                      );
                    },
                    child: CustomPaint(
                      painter: _ShapBarPainter(
                        item: item,
                        progress: _controller.value,
                        textStyle: Theme.of(context).textTheme.bodyMedium ?? const TextStyle(fontSize: 14),
                      ),
                      child: const SizedBox(height: 54),
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _ShapBarPainter extends CustomPainter {
  const _ShapBarPainter({
    required this.item,
    required this.progress,
    required this.textStyle,
  });

  final FeatureImportance item;
  final double progress;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    const labelWidth = 118.0;
    const scoreWidth = 56.0;
    const barHeight = 14.0;
    const barRadius = Radius.circular(999);
    final barLeft = labelWidth + 8;
    final barRight = size.width - scoreWidth - 8;
    final barWidth = (barRight - barLeft).clamp(0.0, size.width);
    final top = (size.height - barHeight) / 2;
    final backgroundPaint = Paint()..color = AppColors.neutral100;
    final foregroundPaint = Paint()..color = item.isRiskIncreasing ? AppColors.riskHigh : AppColors.riskLow;

    final scoreFactor = item.score.clamp(0.0, 1.0) * progress;
    final filledWidth = barWidth * scoreFactor;

    final labelPainter = TextPainter(
      text: TextSpan(text: item.name, style: textStyle),
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: labelWidth - 8);
    labelPainter.paint(canvas, const Offset(0, 8));

    final backgroundRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(barLeft, top, barWidth, barHeight),
      barRadius,
    );
    canvas.drawRRect(backgroundRect, backgroundPaint);

    final foregroundRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(barLeft, top, filledWidth, barHeight),
      barRadius,
    );
    canvas.drawRRect(foregroundRect, foregroundPaint);

    final scoreText = '${((item.score.clamp(0.0, 1.0)) * 100).toStringAsFixed(0)}%';
    final scorePainter = TextPainter(
      text: TextSpan(text: scoreText, style: textStyle.copyWith(fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
    )..layout(maxWidth: scoreWidth);
    scorePainter.paint(canvas, Offset(size.width - scoreWidth, 8));
  }

  @override
  bool shouldRepaint(covariant _ShapBarPainter oldDelegate) {
    return oldDelegate.item != item || oldDelegate.progress != progress || oldDelegate.textStyle != textStyle;
  }
}
