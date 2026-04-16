import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/risk_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ml/explanation_templates.dart';
import '../../../ml/recommendation_engine.dart';
import '../../../services/voice_service.dart';
import '../../providers/checkup_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/ml_provider.dart';
import '../../widgets/shap_bar_chart.dart';

class ExplanationScreen extends ConsumerWidget {
  const ExplanationScreen({
    required this.disease,
    super.key,
  });

  final String disease;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final results = ref.watch(mlProvider).valueOrNull ?? const <RiskResult>[];
    final checkup = ref.watch(checkupProvider).checkupData;
    final result = results.firstWhere(
      (item) => item.disease.toLowerCase() == disease.toLowerCase(),
      orElse: () => const RiskResult(
        disease: '',
        probability: 0,
        level: RiskLevel.low,
        topFactors: [],
        confidence: 0,
      ),
    );
    final explanation = ExplanationTemplates.build(result.disease, result);
    final recommendations = const RecommendationEngine().generate(results, checkup)[result.disease] ?? const [];
    final localizedDisease = l10n.diseaseLabel(result.disease);

    final meaning = switch (result.level) {
      RiskLevel.high => (Icons.warning_amber_rounded, Colors.red, l10n.needsAttention),
      RiskLevel.medium => (Icons.lightbulb_outline, Colors.orange, l10n.lifestyleHelp),
      RiskLevel.low => (Icons.check_circle_outline, Colors.green, l10n.healthyHabits),
    };

    return Scaffold(
      appBar: AppBar(title: Text(localizedDisease)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              Text(
                switch (result.disease.toLowerCase()) {
                  'diabetes' => '🩸',
                  'hypertension' => '🫀',
                  'anemia' => '🧬',
                  _ => '💊',
                },
                style: const TextStyle(fontSize: 32),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(localizedDisease, style: Theme.of(context).textTheme.headlineMedium),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(explanation),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () async {
                      final lang = ref.read(languageProvider);
                      await ref.read(voiceServiceProvider).speak(explanation, lang: lang.ttsCode);
                    },
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(l10n.speak),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.keyFactors, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          ShapBarChart(
            bars: result.topFactors.take(3).toList().asMap().entries.map((entry) {
              final value = (3 - entry.key) / 3;
              final protective = entry.value.toLowerCase().contains('activity');
              return ShapBar(
                label: entry.value,
                value: value,
                valueLabel: '${(value * 100).round()}%',
                isProtective: protective,
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(l10n.whatThisMeans, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          ListTile(
            leading: Icon(meaning.$1, color: meaning.$2),
            title: Text(meaning.$3),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.backLabel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: context,
                      builder: (context) => Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.stepsToImprove, style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 16),
                            ...recommendations.take(3).map(
                              (item) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.check_circle_outline),
                                title: Text(item.title),
                                subtitle: Text(item.description),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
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
