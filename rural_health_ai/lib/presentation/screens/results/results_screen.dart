import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/checkup_provider.dart';
import '../../providers/ml_provider.dart';
import '../../widgets/risk_card.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key});

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final checkup = ref.read(checkupProvider).checkupData;
      ref.read(mlProvider.notifier).evaluate(checkup);
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(mlProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Risk results')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: results.when(
          data: (items) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Screening summary', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (_, index) => RiskCard(
                    diseaseName: items[index].disease,
                    result: items[index],
                    onExplain: () => context.go('/explanation'),
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: items.isEmpty ? null : () => context.go('/explanation'),
                  child: const Text('View explanations'),
                ),
              ),
            ],
          ),
          error: (error, _) => Center(child: Text('Unable to run inference: $error')),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
