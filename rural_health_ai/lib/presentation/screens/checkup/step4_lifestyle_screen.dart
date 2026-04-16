import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/voice_service.dart';
import '../../providers/checkup_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/pictogram_selector.dart';
import '../../widgets/step_progress_bar.dart';
import '../../widgets/voice_button.dart';

class Step4LifestyleScreen extends ConsumerStatefulWidget {
  const Step4LifestyleScreen({super.key});

  @override
  ConsumerState<Step4LifestyleScreen> createState() => _Step4LifestyleScreenState();
}

class _Step4LifestyleScreenState extends ConsumerState<Step4LifestyleScreen> {
  late int _smoking;
  late int _alcohol;
  late int _salt;
  late int _diet;
  late int _activityBucket;

  @override
  void initState() {
    super.initState();
    final checkup = ref.read(checkupProvider).checkupData;
    _smoking = checkup.smokingFreq ?? 0;
    _alcohol = checkup.alcoholFreq ?? 0;
    _salt = checkup.saltIntake ?? 0;
    _diet = _dietBucketFromScore(checkup.dietScore);
    _activityBucket = _activityBucketFromMinutes(checkup.physicalActivityMins);
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakQuestion());
  }

  int _activityBucketFromMinutes(int? mins) {
    if (mins == null) return 0;
    if (mins == 0) return 0;
    if (mins < 30) return 1;
    if (mins <= 60) return 2;
    return 3;
  }

  int _dietBucketFromScore(int? score) {
    if (score == null) return 0;
    if (score <= 2) return 0;
    if (score <= 5) return 1;
    if (score <= 8) return 2;
    return 3;
  }

  int _minsFromBucket(int bucket) => switch (bucket) { 0 => 0, 1 => 20, 2 => 45, _ => 75 };
  int _dietScoreFromBucket(int bucket) => switch (bucket) { 0 => 2, 1 => 5, 2 => 8, _ => 10 };

  Future<void> _speakQuestion() async {
    final l10n = context.l10n;
    final lang = ref.read(languageProvider);
    await ref.read(voiceServiceProvider).speak(l10n.step4Question, lang: lang.ttsCode);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notifier = ref.read(checkupProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.physicalActivity),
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
            const StepProgressBar(currentStep: 4, totalSteps: 5),
            const SizedBox(height: 24),
            Text(l10n.step4Question, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Text(l10n.smoking, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            PictogramSelector<int>(
              value: _smoking,
              onSelectionChanged: (value) => setState(() => _smoking = value),
              items: [
                PictogramOption(value: 0, label: l10n.never, icon: Icons.smoke_free),
                PictogramOption(value: 1, label: l10n.sometimes, icon: Icons.smoking_rooms_outlined),
                PictogramOption(value: 2, label: l10n.often, icon: Icons.smoking_rooms),
                PictogramOption(value: 3, label: l10n.daily, icon: Icons.local_fire_department_outlined),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.alcohol, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            PictogramSelector<int>(
              value: _alcohol,
              onSelectionChanged: (value) => setState(() => _alcohol = value),
              items: [
                PictogramOption(value: 0, label: l10n.never, icon: Icons.no_drinks_outlined),
                PictogramOption(value: 1, label: l10n.sometimes, icon: Icons.local_bar_outlined),
                PictogramOption(value: 2, label: l10n.often, icon: Icons.wine_bar_outlined),
                PictogramOption(value: 3, label: l10n.daily, icon: Icons.liquor_outlined),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.physicalActivity, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            PictogramSelector<int>(
              value: _activityBucket,
              onSelectionChanged: (value) => setState(() => _activityBucket = value),
              items: [
                PictogramOption(value: 0, label: l10n.none, icon: Icons.airline_seat_flat_rounded),
                PictogramOption(value: 1, label: l10n.light, icon: Icons.directions_walk_outlined),
                PictogramOption(value: 2, label: l10n.moderate, icon: Icons.directions_walk),
                PictogramOption(value: 3, label: l10n.active, icon: Icons.directions_run),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.saltIntake, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            PictogramSelector<int>(
              value: _salt,
              onSelectionChanged: (value) => setState(() => _salt = value),
              items: [
                PictogramOption(value: 0, label: l10n.low, icon: Icons.soup_kitchen_outlined),
                PictogramOption(value: 1, label: l10n.medium, icon: Icons.kitchen_outlined),
                PictogramOption(value: 2, label: l10n.high, icon: Icons.restaurant_outlined),
                PictogramOption(value: 3, label: l10n.veryHigh, icon: Icons.warning_amber_rounded),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.dietQuality, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            PictogramSelector<int>(
              value: _diet,
              onSelectionChanged: (value) => setState(() => _diet = value),
              items: [
                PictogramOption(value: 0, label: l10n.poor, icon: Icons.no_meals_outlined),
                PictogramOption(value: 1, label: l10n.fair, icon: Icons.ramen_dining_outlined),
                PictogramOption(value: 2, label: l10n.good, icon: Icons.dinner_dining_outlined),
                PictogramOption(value: 3, label: l10n.veryGood, icon: Icons.local_dining_outlined),
              ],
            ),
            const SizedBox(height: 16),
            VoiceButton(
              onListenResult: (transcript) {
                final value = VoiceParser.parseFrequency(transcript);
                if (value == null) {
                  return;
                }
                final normalized = transcript.toLowerCase();
                setState(() {
                  if (normalized.contains('smok') || normalized.contains('धूम्र') || normalized.contains('धुम्र')) {
                    _smoking = value;
                  } else if (normalized.contains('alco') || normalized.contains('शराब') || normalized.contains('मद्य')) {
                    _alcohol = value;
                  } else if (normalized.contains('salt') || normalized.contains('नमक') || normalized.contains('मीठ')) {
                    _salt = value;
                  } else if (normalized.contains('diet') || normalized.contains('आहार') || normalized.contains('खाना')) {
                    _diet = value;
                  } else {
                    _activityBucket = value;
                  }
                });
              },
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/checkup/step/3'),
                    child: Text(l10n.backLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      notifier.updateField('smokingFreq', _smoking);
                      notifier.updateField('alcoholFreq', _alcohol);
                      notifier.updateField('saltIntake', _salt);
                      notifier.updateField('physicalActivityMins', _minsFromBucket(_activityBucket));
                      notifier.updateField('dietScore', _dietScoreFromBucket(_diet));
                      notifier.nextStep();
                      context.go('/checkup/step/5');
                    },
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
