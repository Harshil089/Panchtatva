import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/checkup_provider.dart';
import '../../widgets/step_progress_bar.dart';

class Step2BodyMeasuresScreen extends ConsumerStatefulWidget {
  const Step2BodyMeasuresScreen({super.key});

  @override
  ConsumerState<Step2BodyMeasuresScreen> createState() => _Step2BodyMeasuresScreenState();
}

class _Step2BodyMeasuresScreenState extends ConsumerState<Step2BodyMeasuresScreen> {
  late final TextEditingController _weightController;
  late final TextEditingController _heightController;

  @override
  void initState() {
    super.initState();
    final checkup = ref.read(checkupProvider).checkupData;
    _weightController = TextEditingController(text: checkup.weight?.toString() ?? '');
    _heightController = TextEditingController(text: checkup.height?.toString() ?? '');
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bmi = ref.watch(checkupProvider).checkupData.bmi;

    return Scaffold(
      appBar: AppBar(title: const Text('Body measures')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const StepProgressBar(currentStep: 2, totalSteps: 5),
            const SizedBox(height: 24),
            TextField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              onChanged: (value) => ref.read(checkupProvider.notifier).updateField('weight', double.tryParse(value)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _heightController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Height (cm)'),
              onChanged: (value) => ref.read(checkupProvider.notifier).updateField('height', double.tryParse(value)),
            ),
            const SizedBox(height: 24),
            Text('BMI: ${bmi?.toStringAsFixed(1) ?? '--'}'),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/checkup/step1'),
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => context.go('/checkup/step3'),
                    child: const Text('Continue'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
