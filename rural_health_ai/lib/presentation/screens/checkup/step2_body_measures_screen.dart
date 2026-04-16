import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/voice_service.dart';
import '../../providers/checkup_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/step_progress_bar.dart';
import '../../widgets/voice_button.dart';

class Step2BodyMeasuresScreen extends ConsumerStatefulWidget {
  const Step2BodyMeasuresScreen({super.key});

  @override
  ConsumerState<Step2BodyMeasuresScreen> createState() => _Step2BodyMeasuresScreenState();
}

class _Step2BodyMeasuresScreenState extends ConsumerState<Step2BodyMeasuresScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakQuestion());
  }

  Future<void> _speakQuestion() async {
    final l10n = context.l10n;
    final lang = ref.read(languageProvider);
    await ref.read(voiceServiceProvider).speak(l10n.step2Question, lang: lang.ttsCode);
  }

  (String, Color) _bmiLabel(double? bmi, AppLocalizations l10n) {
    if (bmi == null) {
      return ('--', AppColors.neutral500);
    }
    if (bmi < 18.5) return (l10n.underweight, AppColors.riskMedium);
    if (bmi < 25) return (l10n.normal, AppColors.riskLow);
    if (bmi < 30) return (l10n.overweight, AppColors.riskMedium);
    return (l10n.obese, AppColors.riskHigh);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final checkup = ref.watch(checkupProvider).checkupData;
    final notifier = ref.read(checkupProvider.notifier);
    final height = checkup.height ?? 165;
    final weight = checkup.weight ?? 65;
    final bmiInfo = _bmiLabel(checkup.bmi, l10n);
    final canContinue = checkup.height != null && checkup.weight != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.height),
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
        child: ListView(
          children: [
            const StepProgressBar(currentStep: 2, totalSteps: 5),
            const SizedBox(height: 24),
            Text(l10n.step2Question, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            Text('${l10n.height}: ${height.toStringAsFixed(0)} cm'),
            Slider(
              min: 100,
              max: 220,
              value: height.clamp(100, 220),
              onChanged: (value) => notifier.updateField('height', value),
            ),
            const SizedBox(height: 8),
            Text('${l10n.weight}: ${weight.toStringAsFixed(0)} kg'),
            Slider(
              min: 20,
              max: 150,
              value: weight.clamp(20, 150),
              onChanged: (value) => notifier.updateField('weight', value),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: bmiInfo.$2.withOpacity(0.1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                '${l10n.bmi}: ${checkup.bmi?.toStringAsFixed(1) ?? '--'} — ${bmiInfo.$1}',
                style: TextStyle(color: bmiInfo.$2, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 20),
            VoiceButton(
              onListenResult: (transcript) {
                final heightValue = VoiceParser.parseHeight(transcript);
                final weightValue = VoiceParser.parseWeight(transcript);
                if (heightValue != null) {
                  notifier.updateField('height', heightValue);
                }
                if (weightValue != null) {
                  notifier.updateField('weight', weightValue);
                }
              },
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/checkup/step/1'),
                    child: Text(l10n.backLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: canContinue
                        ? () {
                            notifier.nextStep();
                            context.go('/checkup/step/3');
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
