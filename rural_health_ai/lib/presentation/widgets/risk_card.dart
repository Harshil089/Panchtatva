import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../domain/entities/risk_result.dart';
import '../../l10n/app_localizations.dart';

class RiskCard extends StatelessWidget {
  const RiskCard({
    required this.diseaseName,
    required this.result,
    required this.onExplain,
    required this.onWhatCanIDo,
    super.key,
  });

  final String diseaseName;
  final RiskResult result;
  final VoidCallback onExplain;
  final VoidCallback onWhatCanIDo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (color, background, label) = switch (result.level) {
      RiskLevel.low => (AppColors.riskLow, AppColors.riskLowBg, l10n.low),
      RiskLevel.medium => (AppColors.riskMedium, AppColors.riskMediumBg, l10n.medium),
      RiskLevel.high => (AppColors.riskHigh, AppColors.riskHighBg, l10n.high),
    };
    final confidenceLabel = result.confidence >= 0.8
        ? l10n.confidenceHigh
        : result.confidence >= 0.6
            ? l10n.confidenceMedium
            : l10n.confidenceLow;
    final emoji = switch (diseaseName.toLowerCase()) {
      'diabetes' => '🩸',
      'hypertension' => '🫀',
      'anemia' => '🧬',
      _ => '💊',
    };
    final localizedDisease = l10n.diseaseLabel(diseaseName);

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
                child: Text(localizedDisease, style: Theme.of(context).textTheme.titleLarge),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: result.probability.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 700),
            builder: (context, value, child) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${(value * 100).toStringAsFixed(1)}%', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                    color: color,
                    backgroundColor: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(confidenceLabel),
            ],
          ),
          const SizedBox(height: 8),
          Text('${l10n.keyFactors}: ${result.topFactors.join(', ')}'),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onExplain,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text(l10n.explain),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: onWhatCanIDo,
                  child: Text(l10n.whatCanIDo),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
