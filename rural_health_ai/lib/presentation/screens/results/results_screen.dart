import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/database/dao/checkup_dao.dart';
import '../../../domain/entities/checkup.dart';
import '../../../domain/entities/recommendation.dart';
import '../../../domain/entities/risk_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ml/imputer.dart';
import '../../../ml/recommendation_engine.dart';
import '../../../services/llm_service.dart';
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
  final Imputer _imputer = const Imputer();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final checkup = _imputer.inferMissing(ref.read(checkupProvider).checkupData);
      ref.read(checkupProvider.notifier).setCheckup(checkup);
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
    final checkup = ref.read(checkupProvider).checkupData;
    final results = ref.read(mlProvider).valueOrNull ?? const <RiskResult>[];
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _RecommendationsSheet(
        disease: disease,
        checkup: checkup,
        results: results,
        recommendationEngine: _recommendationEngine,
        onSave: _saveReport,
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

class _RecommendationsSheet extends ConsumerStatefulWidget {
  const _RecommendationsSheet({
    required this.disease,
    required this.checkup,
    required this.results,
    required this.recommendationEngine,
    required this.onSave,
  });

  final String disease;
  final Checkup checkup;
  final List<RiskResult> results;
  final RecommendationEngine recommendationEngine;
  final Future<void> Function() onSave;

  @override
  ConsumerState<_RecommendationsSheet> createState() => _RecommendationsSheetState();
}

class _RecommendationsSheetState extends ConsumerState<_RecommendationsSheet> {
  late List<Recommendation> _recommendations;
  bool _aiEnhanced = false;
  bool _loadingAi = true;

  @override
  void initState() {
    super.initState();
    _recommendations = widget.recommendationEngine.generate(widget.results, widget.checkup)[widget.disease] ?? const [];
    Future.microtask(_enhance);
  }

  Future<void> _enhance() async {
    final llm = ref.read(llmServiceProvider);
    if (!llm.isAvailable) {
      if (mounted) {
        setState(() => _loadingAi = false);
      }
      return;
    }

    final aiItems = await llm.generateRecommendations(widget.results, widget.checkup);
    if (!mounted) {
      return;
    }

    if (aiItems.isNotEmpty) {
      _recommendations = [
        for (var i = 0; i < aiItems.length; i++)
          Recommendation(
            title: aiItems[i],
            description: aiItems[i],
            priority: i + 1,
          ),
      ];
      _aiEnhanced = true;
      final lang = ref.read(languageProvider);
      await ref.read(voiceServiceProvider).speak(
        _recommendations.map((item) => item.title).join('. '),
        lang: lang.ttsCode,
      );
    }

    if (mounted) {
      setState(() => _loadingAi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = ref.watch(languageProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(l10n.stepsToImprove, style: Theme.of(context).textTheme.titleLarge),
                ),
                if (_aiEnhanced)
                  Chip(
                    avatar: const Icon(Icons.auto_awesome_rounded, size: 16),
                    label: Text(l10n.aiEnhanced),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            ..._recommendations.take(3).map(
              (item) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.check_circle_outline),
                title: Text(item.title),
                subtitle: item.description == item.title ? null : Text(item.description),
              ),
            ),
            if (_loadingAi) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () async {
                final text = _recommendations.take(3).map((item) => item.title).join('. ');
                await ref.read(voiceServiceProvider).speak(text, lang: lang.ttsCode);
              },
              icon: const Icon(Icons.volume_up_rounded),
              label: Text(l10n.listenRecommendations),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () async {
                await widget.onSave();
                if (context.mounted) Navigator.of(context).pop();
              },
              child: Text(l10n.saveToReport),
            ),
          ],
        ),
      ),
    );
  }
}
