import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/database/dao/checkup_dao.dart';
import '../../../domain/entities/recommendation.dart';
import '../../../domain/entities/risk_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ml/recommendation_engine.dart';
import '../../../services/voice_service.dart';
import '../../providers/checkup_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/ml_provider.dart';
import '../../widgets/risk_card.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key});

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  bool _spoken = false;
  final RecommendationEngine _recommendationEngine = const RecommendationEngine();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final checkup = ref.read(checkupProvider).checkupData;
      final results = await ref.read(mlProvider.notifier).evaluate(checkup);
      ref.read(checkupProvider.notifier).setRiskResults(results);
      if (mounted) {
        await _speakResults(results);
      }
    });
  }

  Future<void> _speakResults(List<RiskResult> items) async {
    if (_spoken) {
      return;
    }
    _spoken = true;
    final l10n = context.l10n;
    final lang = ref.read(languageProvider);
    await ref.read(voiceServiceProvider).speak(l10n.resultsReady, lang: lang.ttsCode);
    for (final result in items) {
      final level = switch (result.level.name) {
        'low' => l10n.low,
        'medium' => l10n.medium,
        _ => l10n.high,
      };
      await ref.read(voiceServiceProvider).speak(l10n.riskSummary(result.disease, level), lang: lang.ttsCode);
    }
  }

  Future<void> _saveReport() async {
    final checkup = ref.read(checkupProvider).checkupData;
    await CheckupDao().insert(checkup);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.savedReport)),
      );
    }
  }

  Future<void> _showRecommendations(String disease) async {
    final l10n = context.l10n;
    final checkup = ref.read(checkupProvider).checkupData;
    final results = ref.read(mlProvider).valueOrNull ?? const [];
    final recs = _recommendationEngine.generate(results, checkup)[disease] ?? const <Recommendation>[];
    final lang = ref.read(languageProvider);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.stepsToImprove, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              ...recs.take(3).map(
                (item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.check_circle_outline),
                  title: Text(item.title),
                  subtitle: Text(item.description),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () async {
                  final text = recs.take(3).map((item) => '${item.title}. ${item.description}').join(' ');
                  await ref.read(voiceServiceProvider).speak(text, lang: lang.ttsCode);
                },
                icon: const Icon(Icons.volume_up_rounded),
                label: Text(l10n.listenRecommendations),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () async {
                  await _saveReport();
                  if (context.mounted) Navigator.of(context).pop();
                },
                child: Text(l10n.saveToReport),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final results = ref.watch(mlProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.yourHealthReport),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.shareSoon)),
              );
            },
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/checkup/simulation'),
        icon: const Icon(Icons.auto_graph_rounded),
        label: Text(l10n.simulateChanges),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: results.when(
          data: (items) => ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (_, index) => RiskCard(
              diseaseName: items[index].disease,
              result: items[index],
              onExplain: () => context.go('/checkup/results/explain/${items[index].disease}'),
              onWhatCanIDo: () => _showRecommendations(items[index].disease),
            ),
          ),
          error: (error, _) => Center(child: Text(l10n.inferenceError(error))),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
