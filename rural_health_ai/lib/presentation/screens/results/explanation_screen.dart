import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/ml_provider.dart';
import '../../widgets/shap_bar_chart.dart';

class ExplanationScreen extends ConsumerWidget {
  const ExplanationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(mlProvider).valueOrNull ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Why these results?')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Top contributing factors', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          ...results.map(
            (result) => Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(result.disease, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  ShapBarChart(
                    bars: result.topFactors
                        .asMap()
                        .entries
                        .map((entry) => ShapBar(label: entry.value, value: (3 - entry.key) / 3))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
