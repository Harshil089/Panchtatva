import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/entities/checkup.dart';
import '../../../domain/entities/risk_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ml/explanation_templates.dart';
import '../../../ml/preprocessor.dart';
import '../../../ml/recommendation_engine.dart';
import '../../../ml/xai_engine.dart';
import '../../../services/llm_service.dart';
import '../../../services/rag_service.dart';
import '../../../services/voice_service.dart';
import '../../providers/checkup_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/ml_provider.dart';
import '../../widgets/shap_bar_chart.dart';

class ExplanationScreen extends ConsumerStatefulWidget {
  const ExplanationScreen({
    required this.disease,
    super.key,
  });

  final String disease;

  @override
  ConsumerState<ExplanationScreen> createState() => _ExplanationScreenState();
}

class _ExplanationScreenState extends ConsumerState<ExplanationScreen> {
  bool _loading = true;
  bool _expertMode = false;
  bool _aiGenerated = false;
  String _explanation = '';
  List<FeatureImportance> _xaiItems = const [];
  List<double> _rawFeatureVector = const [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _expertMode = prefs.getBool('expert_mode') ?? false;

    final l10n = context.l10n;
    final results = ref.read(mlProvider).valueOrNull ?? const <RiskResult>[];
    final checkup = ref.read(checkupProvider).checkupData;
    final result = results.firstWhere(
      (item) => item.disease.toLowerCase() == widget.disease.toLowerCase(),
      orElse: () => const RiskResult(
        disease: '',
        probability: 0,
        level: RiskLevel.low,
        topFactors: [],
        confidence: 0,
      ),
    );

    final rag = ref.read(ragServiceProvider);
    await rag.initialize();
    final snippets = rag.retrieve('${result.disease} ${result.topFactors.join(" ")}', disease: result.disease.toLowerCase(), topK: 3);
    final llm = ref.read(llmServiceProvider);
    String explanation = ExplanationTemplates.build(result.disease, result);
    var aiGenerated = false;

    if (llm.isAvailable) {
      explanation = await llm.generateExplanation(
        result,
        checkup,
        snippets.map((snippet) => snippet.text).toList(),
      );
      aiGenerated = explanation.trim().isNotEmpty;
    }

    final preprocessor = ref.read(preprocessorProvider);
    final params = await preprocessor.loadBundledParams();
    final xai = XaiEngine(runner: ref.read(onnxRunnerProvider), preprocessor: preprocessor);
    final modelName = result.disease.toLowerCase();
    final featureVector = _buildVector(preprocessor, params, checkup, modelName);
    final baselineVector = preprocessor.baselineVectorFor(params, modelName);
    final featureNames = preprocessor.featureOrderFor(params, modelName);
    final language = ref.read(languageProvider).code;
    final xaiItems = await xai.computeFeatureImportance(
      disease: result.disease,
      featureVector: featureVector,
      baselineVector: baselineVector,
      featureNames: featureNames,
      checkup: checkup,
    );

    if (!mounted) {
      return;
    }
    setState(() {
      _loading = false;
      _expertMode = prefs.getBool('expert_mode') ?? false;
      _aiGenerated = aiGenerated;
      _explanation = explanation;
      _rawFeatureVector = featureVector;
      _xaiItems = xaiItems
          .map(
            (item) => FeatureImportance(
              name: xai.humanizeFeatureName(item.name, language),
              score: item.score,
              isRiskIncreasing: item.isRiskIncreasing,
              value: item.value,
            ),
          )
          .toList();
    });
  }

  List<double> _buildVector(
    Preprocessor preprocessor,
    Map<String, dynamic> params,
    Checkup checkup,
    String modelName,
  ) {
    switch (modelName) {
      case 'diabetes':
        return preprocessor.buildDiabetesFeatureVector(checkup, params);
      case 'hypertension':
        return preprocessor.buildHypertensionFeatureVector(checkup, params);
      default:
        return preprocessor.buildAnemiaFeatureVector(checkup, params);
    }
  }

  Future<void> _toggleExpertMode() async {
    final prefs = await SharedPreferences.getInstance();
    final next = !_expertMode;
    await prefs.setBool('expert_mode', next);
    if (!mounted) {
      return;
    }
    setState(() => _expertMode = next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final results = ref.watch(mlProvider).valueOrNull ?? const <RiskResult>[];
    final checkup = ref.watch(checkupProvider).checkupData;
    final result = results.firstWhere(
      (item) => item.disease.toLowerCase() == widget.disease.toLowerCase(),
      orElse: () => const RiskResult(
        disease: '',
        probability: 0,
        level: RiskLevel.low,
        topFactors: [],
        confidence: 0,
      ),
    );
    final localizedDisease = l10n.diseaseLabel(result.disease);
    final meaning = switch (result.level) {
      RiskLevel.high => (Icons.warning_amber_rounded, Colors.red, l10n.needsAttention),
      RiskLevel.medium => (Icons.lightbulb_outline, Colors.orange, l10n.lifestyleHelp),
      RiskLevel.low => (Icons.check_circle_outline, Colors.green, l10n.healthyHabits),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(localizedDisease),
        actions: [
          IconButton(
            tooltip: l10n.expertMode,
            onPressed: _toggleExpertMode,
            icon: Icon(_expertMode ? Icons.science : Icons.science_outlined),
          ),
        ],
      ),
      body: _loading
          ? ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(l10n.generatingAiExplanation, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                Container(height: 120, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(18))),
                const SizedBox(height: 16),
                Container(height: 100, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(18))),
              ],
            )
          : ListView(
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
                    if (_aiGenerated)
                      Tooltip(
                        message: l10n.localAiInfo,
                        child: Chip(
                          avatar: const Icon(Icons.memory_rounded, size: 16),
                          label: Text(l10n.aiGenerated),
                        ),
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
                        Text(_explanation),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () async {
                            final lang = ref.read(languageProvider);
                            await ref.read(voiceServiceProvider).speak(_explanation, lang: lang.ttsCode);
                          },
                          icon: const Icon(Icons.volume_up_rounded),
                          label: Text(l10n.speak),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_expertMode) ...[
                  const SizedBox(height: 20),
                  Text(l10n.keyFactors, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  ShapBarChart(items: _xaiItems),
                  const SizedBox(height: 20),
                  Text(l10n.rawProbability, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('${(result.probability * 100).toStringAsFixed(1)}%'),
                  const SizedBox(height: 20),
                  Text(l10n.featureValues, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  ..._rawFeatureVector.asMap().entries.map(
                        (entry) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text('f${entry.key + 1}'),
                          trailing: Text(entry.value.toStringAsFixed(3)),
                        ),
                      ),
                ],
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
                          final recommendations = const RecommendationEngine().generate(results, checkup)[result.disease] ?? const [];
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
                                          subtitle: item.description == item.title ? null : Text(item.description),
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
