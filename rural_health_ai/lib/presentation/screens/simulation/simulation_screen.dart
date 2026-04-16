import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/risk_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/voice_service.dart';
import '../../providers/checkup_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/ml_provider.dart';
import '../../providers/simulation_provider.dart';
import '../../widgets/risk_card.dart';

class SimulationScreen extends ConsumerStatefulWidget {
  const SimulationScreen({super.key});

  @override
  ConsumerState<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends ConsumerState<SimulationScreen> {
  late SimulationParams _params;

  @override
  void initState() {
    super.initState();
    final checkup = ref.read(checkupProvider).checkupData;
    _params = SimulationParams.fromCheckup(checkup);
    Future.microtask(() => ref.read(simulationProvider.notifier).simulate(checkup, _params));
  }

  Future<void> _update() async {
    await ref.read(simulationProvider.notifier).simulate(ref.read(checkupProvider).checkupData, _params);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final checkup = ref.watch(checkupProvider).checkupData;
    final current = ref.watch(mlProvider).valueOrNull ?? const <RiskResult>[];
    final simulated = ref.watch(simulationProvider).valueOrNull ?? current;
    final currentMap = {for (final item in current) item.disease: item};
    final simulatedMap = {for (final item in simulated) item.disease: item};
    final highestBefore = [...current]..sort((a, b) => b.probability.compareTo(a.probability));
    final highestAfter = highestBefore.isEmpty
        ? null
        : simulatedMap[highestBefore.first.disease] ?? highestBefore.first;
    final narrative = highestBefore.isEmpty
        ? 'Adjust lifestyle sliders to see how risk may change.'
        : 'Based on these changes, your ${highestBefore.first.disease} risk would change from ${highestBefore.first.level.name} to ${highestAfter?.level.name ?? highestBefore.first.level.name}.';
    final celebrate = highestBefore.isNotEmpty && highestAfter != null && highestAfter.level.index < highestBefore.first.level.index;
    final targetWeight = (checkup.weight ?? 60) + _params.weightDeltaKg;

    return Scaffold(
      appBar: AppBar(title: const Text('See how lifestyle changes help')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: current
                .map((item) => Chip(
                      label: Text('${item.disease}: ${item.level.name}'),
                      backgroundColor: switch (item.level) {
                        RiskLevel.low => Colors.green.shade100,
                        RiskLevel.medium => Colors.amber.shade100,
                        RiskLevel.high => Colors.red.shade100,
                      },
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          _SliderCard(
            icon: Icons.monitor_weight_outlined,
            label: 'Weight change',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_params.weightDeltaKg.toStringAsFixed(0)} kg | BMI ${(targetWeight / (((checkup.height ?? 165) / 100) * ((checkup.height ?? 165) / 100))).toStringAsFixed(1)}'),
                Slider(
                  min: -20,
                  max: 5,
                  value: _params.weightDeltaKg,
                  onChanged: (value) {
                    setState(() => _params = SimulationParams(
                          weightDeltaKg: value,
                          activityMinsPerDay: _params.activityMinsPerDay,
                          saltIntake: _params.saltIntake,
                          dietScore: _params.dietScore,
                          smokingFreq: _params.smokingFreq,
                          glucoseDeltaPercent: _params.glucoseDeltaPercent,
                        ));
                    _update();
                  },
                ),
              ],
            ),
          ),
          _SliderCard(
            icon: Icons.directions_walk_rounded,
            label: 'Physical activity',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_params.activityMinsPerDay} mins/day'),
                Slider(
                  min: 0,
                  max: 120,
                  value: _params.activityMinsPerDay.toDouble(),
                  onChanged: (value) {
                    setState(() => _params = SimulationParams(
                          weightDeltaKg: _params.weightDeltaKg,
                          activityMinsPerDay: value.round(),
                          saltIntake: _params.saltIntake,
                          dietScore: _params.dietScore,
                          smokingFreq: _params.smokingFreq,
                          glucoseDeltaPercent: _params.glucoseDeltaPercent,
                        ));
                    _update();
                  },
                ),
              ],
            ),
          ),
          _SliderCard(
            icon: Icons.soup_kitchen_outlined,
            label: 'Salt intake',
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Low')),
                ButtonSegment(value: 1, label: Text('Medium')),
                ButtonSegment(value: 2, label: Text('High')),
                ButtonSegment(value: 3, label: Text('Very High')),
              ],
              selected: {_params.saltIntake},
              onSelectionChanged: (value) {
                setState(() => _params = SimulationParams(
                      weightDeltaKg: _params.weightDeltaKg,
                      activityMinsPerDay: _params.activityMinsPerDay,
                      saltIntake: value.first,
                      dietScore: _params.dietScore,
                      smokingFreq: _params.smokingFreq,
                      glucoseDeltaPercent: _params.glucoseDeltaPercent,
                    ));
                _update();
              },
            ),
          ),
          _SliderCard(
            icon: Icons.dinner_dining_outlined,
            label: 'Diet quality',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Score ${_params.dietScore}/10'),
                Slider(
                  min: 0,
                  max: 10,
                  value: _params.dietScore.toDouble(),
                  onChanged: (value) {
                    setState(() => _params = SimulationParams(
                          weightDeltaKg: _params.weightDeltaKg,
                          activityMinsPerDay: _params.activityMinsPerDay,
                          saltIntake: _params.saltIntake,
                          dietScore: value.round(),
                          smokingFreq: _params.smokingFreq,
                          glucoseDeltaPercent: _params.glucoseDeltaPercent,
                        ));
                    _update();
                  },
                ),
              ],
            ),
          ),
          if ((checkup.smokingFreq ?? 0) > 0)
            _SliderCard(
              icon: Icons.smoking_rooms_outlined,
              label: 'Smoking',
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Never')),
                  ButtonSegment(value: 1, label: Text('Occasionally')),
                  ButtonSegment(value: 3, label: Text('Daily')),
                ],
                selected: {_params.smokingFreq == 2 ? 3 : _params.smokingFreq},
                onSelectionChanged: (value) {
                  setState(() => _params = SimulationParams(
                        weightDeltaKg: _params.weightDeltaKg,
                        activityMinsPerDay: _params.activityMinsPerDay,
                        saltIntake: _params.saltIntake,
                        dietScore: _params.dietScore,
                        smokingFreq: value.first,
                        glucoseDeltaPercent: _params.glucoseDeltaPercent,
                      ));
                  _update();
                },
              ),
            ),
          if ((currentMap['Diabetes']?.level.index ?? 0) >= RiskLevel.medium.index)
            _SliderCard(
              icon: Icons.bloodtype_outlined,
              label: 'Glucose management',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${_params.glucoseDeltaPercent.toStringAsFixed(0)}%'),
                  Slider(
                    min: -40,
                    max: 0,
                    value: _params.glucoseDeltaPercent,
                    onChanged: (value) {
                      setState(() => _params = SimulationParams(
                            weightDeltaKg: _params.weightDeltaKg,
                            activityMinsPerDay: _params.activityMinsPerDay,
                            saltIntake: _params.saltIntake,
                            dietScore: _params.dietScore,
                            smokingFreq: _params.smokingFreq,
                            glucoseDeltaPercent: value,
                          ));
                      _update();
                    },
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(narrative),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => ref.read(voiceServiceProvider).speak(narrative, lang: ref.read(languageProvider).ttsCode),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(l10n.speak),
                  ),
                  if (celebrate) ...[
                    const SizedBox(height: 12),
                    AnimatedScale(
                      scale: celebrate ? 1 : 0.8,
                      duration: const Duration(milliseconds: 400),
                      child: const Row(
                        children: [
                          Icon(Icons.celebration_rounded, color: Colors.green),
                          SizedBox(width: 8),
                          Text('Best possible outcome is improving'),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() => _params = _params.healthiest(checkup));
                    _update();
                  },
                  child: const Text('Best case scenario'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    final plan = 'Walk ${_params.activityMinsPerDay} minutes daily. Improve diet score to ${_params.dietScore}/10. Reduce salt. Target weight: ${targetWeight.toStringAsFixed(0)} kg.';
                    ref.read(checkupProvider.notifier).updateField('simulationPlan', plan);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Plan saved')));
                  },
                  child: const Text('Save this plan'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...simulated.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: RiskCard(
                diseaseName: item.disease,
                result: item,
                onExplain: () {},
                onWhatCanIDo: () {},
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderCard extends StatelessWidget {
  const _SliderCard({
    required this.icon,
    required this.label,
    required this.child,
  });

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Icon(icon), const SizedBox(width: 8), Text(label, style: Theme.of(context).textTheme.titleMedium)]),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
