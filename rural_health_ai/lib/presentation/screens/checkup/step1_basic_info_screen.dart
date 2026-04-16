import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/voice_service.dart';
import '../../providers/checkup_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/step_progress_bar.dart';
import '../../widgets/voice_button.dart';

class Step1BasicInfoScreen extends ConsumerStatefulWidget {
  const Step1BasicInfoScreen({super.key});

  @override
  ConsumerState<Step1BasicInfoScreen> createState() => _Step1BasicInfoScreenState();
}

class _Step1BasicInfoScreenState extends ConsumerState<Step1BasicInfoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakQuestion());
  }

  Future<void> _speakQuestion() async {
    final l10n = context.l10n;
    final lang = ref.read(languageProvider);
    await ref.read(voiceServiceProvider).speak(l10n.step1Question, lang: lang.ttsCode);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(checkupProvider);
    final checkup = state.checkupData;
    final notifier = ref.read(checkupProvider.notifier);
    final age = checkup.age ?? 30;
    final needsPregnancy = checkup.sex == 'Female' && age >= 14 && age <= 50;
    final canContinue = checkup.age != null && checkup.sex != null && (!needsPregnancy || checkup.isPregnant != null);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.age),
        actions: [
          IconButton(
            tooltip: l10n.repeatQuestion,
            onPressed: _speakQuestion,
            icon: const Icon(Icons.volume_up_rounded),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StepProgressBar(currentStep: 1, totalSteps: 5),
            const SizedBox(height: 24),
            Text(l10n.step1Question, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  color: Theme.of(context).cardColor,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton.filledTonal(
                      onPressed: () => notifier.updateField('age', (age - 1).clamp(1, 110)),
                      icon: const Icon(Icons.remove),
                    ),
                    const SizedBox(width: 24),
                    Column(
                      children: [
                        Text('$age', style: Theme.of(context).textTheme.displayMedium),
                        Text(l10n.years),
                      ],
                    ),
                    const SizedBox(width: 24),
                    IconButton.filled(
                      onPressed: () => notifier.updateField('age', (age + 1).clamp(1, 110)),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.sex, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _RoundedIconButton(
                    label: l10n.male,
                    icon: Icons.person_outline,
                    selected: checkup.sex == 'Male',
                    onTap: () => notifier.updateField('sex', 'Male'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RoundedIconButton(
                    label: l10n.female,
                    icon: Icons.person_2_outlined,
                    selected: checkup.sex == 'Female',
                    onTap: () => notifier.updateField('sex', 'Female'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RoundedIconButton(
                    label: l10n.other,
                    icon: Icons.transgender_rounded,
                    selected: checkup.sex == 'Other',
                    onTap: () => notifier.updateField('sex', 'Other'),
                  ),
                ),
              ],
            ),
            if (needsPregnancy) ...[
              const SizedBox(height: 20),
              Text(l10n.pregnancy, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: true, label: Text(l10n.yes)),
                  ButtonSegment(value: false, label: Text(l10n.no)),
                ],
                selected: {
                  if (checkup.isPregnant != null) checkup.isPregnant!,
                },
                onSelectionChanged: (selection) => notifier.updateField('isPregnant', selection.first),
              ),
            ],
            const SizedBox(height: 20),
            VoiceButton(
              onListenResult: (transcript) {
                final parsedAge = VoiceParser.parseAge(transcript);
                final yesNo = VoiceParser.parseYesNo(transcript);
                if (parsedAge != null) {
                  notifier.updateField('age', parsedAge.clamp(1, 110));
                }
                final normalized = transcript.toLowerCase();
                if (normalized.contains('female') || normalized.contains('woman') || normalized.contains('महिला') || normalized.contains('स्त्री')) {
                  notifier.updateField('sex', 'Female');
                } else if (normalized.contains('male') || normalized.contains('man') || normalized.contains('पुरुष')) {
                  notifier.updateField('sex', 'Male');
                } else if (normalized.contains('other')) {
                  notifier.updateField('sex', 'Other');
                }
                if (needsPregnancy && yesNo != null) {
                  notifier.updateField('isPregnant', yesNo);
                }
              },
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/checkup/intro'),
                    child: Text(l10n.backLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: canContinue
                        ? () {
                            notifier.nextStep();
                            context.go('/checkup/step/2');
                          }
                        : null,
                    child: Text(l10n.continueLabel),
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

class _RoundedIconButton extends StatelessWidget {
  const _RoundedIconButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? Colors.blue.withOpacity(0.08) : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? Colors.blue : Colors.grey.shade300, width: 1.4),
        ),
        child: Column(
          children: [
            Icon(icon),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
