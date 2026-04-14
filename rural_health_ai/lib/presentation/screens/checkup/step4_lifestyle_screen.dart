import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/checkup_provider.dart';
import '../../widgets/step_progress_bar.dart';

class Step4LifestyleScreen extends ConsumerWidget {
  const Step4LifestyleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lifestyle')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: ListView(
          children: [
            const StepProgressBar(currentStep: 4, totalSteps: 5),
            const SizedBox(height: 24),
            _SliderField(
              title: 'Smoking frequency',
              max: 3,
              onChanged: (value) => ref.read(checkupProvider.notifier).updateField('smokingFreq', value.toInt()),
            ),
            _SliderField(
              title: 'Alcohol frequency',
              max: 3,
              onChanged: (value) => ref.read(checkupProvider.notifier).updateField('alcoholFreq', value.toInt()),
            ),
            _SliderField(
              title: 'Salt intake',
              max: 3,
              onChanged: (value) => ref.read(checkupProvider.notifier).updateField('saltIntake', value.toInt()),
            ),
            _SliderField(
              title: 'Physical activity (mins/week)',
              max: 200,
              onChanged: (value) =>
                  ref.read(checkupProvider.notifier).updateField('physicalActivityMins', value.toInt()),
            ),
            _SliderField(
              title: 'Diet score',
              max: 10,
              onChanged: (value) => ref.read(checkupProvider.notifier).updateField('dietScore', value.toInt()),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/checkup/step3'),
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => context.go('/checkup/step5'),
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

class _SliderField extends StatefulWidget {
  const _SliderField({
    required this.title,
    required this.max,
    required this.onChanged,
  });

  final String title;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  State<_SliderField> createState() => _SliderFieldState();
}

class _SliderFieldState extends State<_SliderField> {
  double value = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${widget.title}: ${value.round()}'),
        Slider(
          value: value,
          min: 0,
          max: widget.max,
          onChanged: (next) {
            setState(() => value = next);
            widget.onChanged(next);
          },
        ),
      ],
    );
  }
}
