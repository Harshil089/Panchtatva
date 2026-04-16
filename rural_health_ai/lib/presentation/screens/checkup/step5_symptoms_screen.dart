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

class Step5SymptomsScreen extends ConsumerStatefulWidget {
  const Step5SymptomsScreen({super.key});

  @override
  ConsumerState<Step5SymptomsScreen> createState() => _Step5SymptomsScreenState();
}

class _Step5SymptomsScreenState extends ConsumerState<Step5SymptomsScreen> {
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    final c = ref.read(checkupProvider).checkupData;
    _selected = {
      if (c.fatigue == true) 'fatigue',
      if (c.dizziness == true) 'dizziness',
      if (c.frequentUrination == true) 'frequentUrination',
      if (c.blurredVision == true) 'blurredVision',
      if (c.headaches == true) 'headaches',
      if (c.shortnessOfBreath == true) 'shortnessOfBreath',
      if (c.paleSkin == true) 'paleSkin',
      if (c.swollenFeet == true) 'swollenFeet',
    };
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakQuestion());
  }

  Future<void> _speakQuestion() async {
    final l10n = context.l10n;
    final lang = ref.read(languageProvider);
    await ref.read(voiceServiceProvider).speak(l10n.step5Question, lang: lang.ttsCode);
    await ref.read(voiceServiceProvider).speak(l10n.symptomVoiceHint, lang: lang.ttsCode);
  }

  void _toggle(String key) {
    setState(() {
      if (_selected.contains(key)) {
        _selected.remove(key);
      } else {
        _selected.add(key);
      }
    });
  }

  void _saveAndContinue() {
    final notifier = ref.read(checkupProvider.notifier);
    notifier.updateField('fatigue', _selected.contains('fatigue'));
    notifier.updateField('dizziness', _selected.contains('dizziness'));
    notifier.updateField('frequentUrination', _selected.contains('frequentUrination'));
    notifier.updateField('blurredVision', _selected.contains('blurredVision'));
    notifier.updateField('headaches', _selected.contains('headaches'));
    notifier.updateField('shortnessOfBreath', _selected.contains('shortnessOfBreath'));
    notifier.updateField('paleSkin', _selected.contains('paleSkin'));
    notifier.updateField('swollenFeet', _selected.contains('swollenFeet'));
    notifier.nextStep();
    context.go('/checkup/results');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final symptoms = [
      _SymptomOption(key: 'fatigue', label: l10n.fatigue, icon: Icons.nightlight_round),
      _SymptomOption(key: 'dizziness', label: l10n.dizziness, icon: Icons.mood_bad_outlined),
      _SymptomOption(key: 'frequentUrination', label: l10n.frequentUrination, icon: Icons.water_drop_outlined),
      _SymptomOption(key: 'blurredVision', label: l10n.blurredVision, icon: Icons.visibility_outlined),
      _SymptomOption(key: 'headaches', label: l10n.headaches, icon: Icons.psychology_alt_outlined),
      _SymptomOption(key: 'shortnessOfBreath', label: l10n.shortnessOfBreath, icon: Icons.air),
      _SymptomOption(key: 'paleSkin', label: l10n.paleSkin, icon: Icons.face_3_outlined),
      _SymptomOption(key: 'swollenFeet', label: l10n.swollenFeet, icon: Icons.accessible_forward_outlined),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.step5Question),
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
          children: [
            const StepProgressBar(currentStep: 5, totalSteps: 5),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(l10n.step5Question, style: Theme.of(context).textTheme.headlineMedium),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                itemCount: symptoms.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemBuilder: (context, index) {
                  final item = symptoms[index];
                  final selected = _selected.contains(item.key);
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _toggle(item.key),
                    child: Ink(
                      decoration: BoxDecoration(
                        color: selected ? AppColors.riskMediumBg : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected ? AppColors.riskMedium : Colors.grey.shade300,
                          width: 1.4,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item.icon, size: 28),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(item.label, textAlign: TextAlign.center),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _selected.clear()),
              child: Text(l10n.noneOfTheAbove),
            ),
            const SizedBox(height: 12),
            VoiceButton(
              onListenResult: (transcript) {
                final lower = transcript.toLowerCase();
                final matches = <String>{};
                if (lower.contains('tired') || lower.contains('fatigue') || lower.contains('थक') || lower.contains('दम')) matches.add('fatigue');
                if (lower.contains('dizzy') || lower.contains('dizziness') || lower.contains('चक्कर') || lower.contains('गरगर')) matches.add('dizziness');
                if (lower.contains('urination') || lower.contains('urine') || lower.contains('पेशाब') || lower.contains('लघवी')) matches.add('frequentUrination');
                if (lower.contains('vision') || lower.contains('blur') || lower.contains('धुंध') || lower.contains('धूसर')) matches.add('blurredVision');
                if (lower.contains('head') || lower.contains('सिर') || lower.contains('डोके')) matches.add('headaches');
                if (lower.contains('breath') || lower.contains('सांस') || lower.contains('धाप')) matches.add('shortnessOfBreath');
                if (lower.contains('pale') || lower.contains('पीली') || lower.contains('फिकी')) matches.add('paleSkin');
                if (lower.contains('feet') || lower.contains('foot') || lower.contains('पैर') || lower.contains('पाय')) matches.add('swollenFeet');
                setState(() => _selected = matches);
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/checkup/step/4'),
                    child: Text(l10n.backLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _saveAndContinue,
                    child: Text(l10n.seeResults),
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

class _SymptomOption {
  const _SymptomOption({
    required this.key,
    required this.label,
    required this.icon,
  });

  final String key;
  final String label;
  final IconData icon;
}
