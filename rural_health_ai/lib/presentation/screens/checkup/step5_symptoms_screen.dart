import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/checkup_provider.dart';
import '../../widgets/step_progress_bar.dart';

class Step5SymptomsScreen extends ConsumerWidget {
  const Step5SymptomsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(checkupProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Symptoms')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const StepProgressBar(currentStep: 5, totalSteps: 5),
            const SizedBox(height: 24),
            _SymptomTile(
              title: 'Fatigue',
              onChanged: (value) => notifier.updateField('fatigue', value),
            ),
            _SymptomTile(
              title: 'Dizziness',
              onChanged: (value) => notifier.updateField('dizziness', value),
            ),
            _SymptomTile(
              title: 'Frequent urination',
              onChanged: (value) => notifier.updateField('frequentUrination', value),
            ),
            _SymptomTile(
              title: 'Blurred vision',
              onChanged: (value) => notifier.updateField('blurredVision', value),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/checkup/step4'),
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => context.go('/results'),
                    child: const Text('See results'),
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

class _SymptomTile extends StatefulWidget {
  const _SymptomTile({
    required this.title,
    required this.onChanged,
  });

  final String title;
  final ValueChanged<bool> onChanged;

  @override
  State<_SymptomTile> createState() => _SymptomTileState();
}

class _SymptomTileState extends State<_SymptomTile> {
  bool selected = false;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: selected,
      title: Text(widget.title),
      onChanged: (value) {
        setState(() => selected = value);
        widget.onChanged(value);
      },
    );
  }
}
