import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/checkup_provider.dart';
import '../../widgets/step_progress_bar.dart';

class Step3VitalsScreen extends ConsumerStatefulWidget {
  const Step3VitalsScreen({super.key});

  @override
  ConsumerState<Step3VitalsScreen> createState() => _Step3VitalsScreenState();
}

class _Step3VitalsScreenState extends ConsumerState<Step3VitalsScreen> {
  @override
  Widget build(BuildContext context) {
    final checkup = ref.watch(checkupProvider).checkupData;

    return Scaffold(
      appBar: AppBar(title: const Text('Vitals')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: ListView(
          children: [
            const StepProgressBar(currentStep: 3, totalSteps: 5),
            const SizedBox(height: 24),
            _NumberField(
              label: 'Systolic BP',
              initialValue: checkup.systolicBP,
              onChanged: (value) => ref.read(checkupProvider.notifier).updateField('systolicBP', value),
            ),
            const SizedBox(height: 16),
            _NumberField(
              label: 'Diastolic BP',
              initialValue: checkup.diastolicBP,
              onChanged: (value) => ref.read(checkupProvider.notifier).updateField('diastolicBP', value),
            ),
            const SizedBox(height: 16),
            _NumberField(
              label: 'Glucose',
              initialValue: checkup.glucose,
              onChanged: (value) => ref.read(checkupProvider.notifier).updateField('glucose', value),
            ),
            const SizedBox(height: 16),
            _NumberField(
              label: 'Hemoglobin',
              initialValue: checkup.hemoglobin,
              onChanged: (value) => ref.read(checkupProvider.notifier).updateField('hemoglobin', value),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/checkup/step2'),
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => context.go('/checkup/step4'),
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

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.onChanged,
    this.initialValue,
  });

  final String label;
  final double? initialValue;
  final ValueChanged<double?> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue?.toString(),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      onChanged: (value) => onChanged(double.tryParse(value)),
    );
  }
}
