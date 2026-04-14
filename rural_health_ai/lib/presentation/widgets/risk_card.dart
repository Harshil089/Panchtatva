import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../domain/entities/risk_result.dart';

class RiskCard extends StatelessWidget {
  const RiskCard({
    required this.result,
    super.key,
  });

  final RiskResult result;

  @override
  Widget build(BuildContext context) {
    final (color, background) = switch (result.level) {
      RiskLevel.low => (AppColors.riskLow, AppColors.riskLowBg),
      RiskLevel.medium => (AppColors.riskMedium, AppColors.riskMediumBg),
      RiskLevel.high => (AppColors.riskHigh, AppColors.riskHighBg),
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.favorite_rounded, color: color),
              const SizedBox(width: 8),
              Text(result.disease, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 10),
          Text('${(result.probability * 100).toStringAsFixed(1)}% risk', style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          Text('Top factors: ${result.topFactors.join(', ')}'),
        ],
      ),
    );
  }
}
