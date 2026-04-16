import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../domain/entities/risk_result.dart';

class RiskCard extends StatefulWidget {
  const RiskCard({
    required this.diseaseName,
    required this.result,
    this.onExplain,
    super.key,
  });

  final String diseaseName;
  final RiskResult result;
  final VoidCallback? onExplain;

  @override
  State<RiskCard> createState() => _RiskCardState();
}

class _RiskCardState extends State<RiskCard> {
  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final (color, background, label) = switch (result.level) {
      RiskLevel.low => (AppColors.riskLow, AppColors.riskLowBg, 'Low'),
      RiskLevel.medium => (AppColors.riskMedium, AppColors.riskMediumBg, 'Medium'),
      RiskLevel.high => (AppColors.riskHigh, AppColors.riskHighBg, 'High'),
    };

    final emoji = switch (widget.diseaseName.toLowerCase()) {
      'diabetes' => '🩸',
      'hypertension' => '🫀',
      'anemia' => '🧬',
      _ => '💊',
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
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
              Text(emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(widget.diseaseName, style: Theme.of(context).textTheme.titleLarge),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  label,
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('${(result.probability * 100).toStringAsFixed(1)}%', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: result.probability.clamp(0.0, 1.0),
              minHeight: 10,
              color: color,
              backgroundColor: Colors.white.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 12),
          Text('Top factors: ${result.topFactors.join(', ')}'),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: widget.onExplain ?? () => context.go('/explanation'),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('Explain'),
            ),
          ),
        ],
      ),
    );
  }
}
