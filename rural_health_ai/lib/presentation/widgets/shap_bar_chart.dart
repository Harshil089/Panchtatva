import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class ShapBar {
  const ShapBar({
    required this.label,
    required this.value,
    required this.valueLabel,
    this.isProtective = false,
  });

  final String label;
  final double value;
  final String valueLabel;
  final bool isProtective;
}

class ShapBarChart extends StatelessWidget {
  const ShapBarChart({
    required this.bars,
    super.key,
  });

  final List<ShapBar> bars;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: bars
          .take(5)
          .map(
            (bar) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(bar.label, style: Theme.of(context).textTheme.bodyMedium),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: bar.value.clamp(0.0, 1.0),
                        minHeight: 12,
                        backgroundColor: AppColors.neutral100,
                        color: bar.isProtective ? AppColors.riskLow : AppColors.riskHigh,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 52,
                    child: Text(bar.valueLabel, textAlign: TextAlign.right),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
