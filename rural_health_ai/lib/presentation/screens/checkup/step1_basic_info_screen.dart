import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/constants/app_strings.dart';
import '../../providers/checkup_provider.dart';
import '../../widgets/pictogram_selector.dart';
import '../../widgets/step_progress_bar.dart';
import '../../widgets/voice_button.dart';

class Step1BasicInfoScreen extends ConsumerStatefulWidget {
  const Step1BasicInfoScreen({super.key});

  @override
  ConsumerState<Step1BasicInfoScreen> createState() => _Step1BasicInfoScreenState();
}

class _Step1BasicInfoScreenState extends ConsumerState<Step1BasicInfoScreen> {
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    scheduleMicrotask(() async {
      await _tts.setSpeechRate(0.42);
      await _tts.speak(AppStrings.basicInfoQuestion);
    });
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    final available = await _speech.initialize();
    if (!available) {
      return;
    }

    setState(() => _isListening = true);
    await _speech.listen(
      onResult: (result) {
        final parsedAge = _extractAge(result.recognizedWords);
        if (parsedAge != null) {
          ref.read(checkupProvider.notifier).updateField('age', parsedAge.clamp(1, 110));
        }
        if (result.finalResult) {
          setState(() => _isListening = false);
        }
      },
    );
  }

  int? _extractAge(String input) {
    final match = RegExp(r'(\d{1,3})').firstMatch(input);
    if (match == null) {
      return null;
    }
    return int.tryParse(match.group(1)!);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(checkupProvider);
    final checkup = state.checkupData;
    final age = checkup.age ?? 30;

    return Scaffold(
      appBar: AppBar(title: const Text('Basic info')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StepProgressBar(currentStep: 1, totalSteps: 5),
            const SizedBox(height: 24),
            Text(AppStrings.basicInfoQuestion, style: Theme.of(context).textTheme.headlineMedium),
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
                      onPressed: () => ref.read(checkupProvider.notifier).updateField('age', (age - 1).clamp(1, 110)),
                      icon: const Icon(Icons.remove),
                    ),
                    const SizedBox(width: 24),
                    Column(
                      children: [
                        Text('$age', style: Theme.of(context).textTheme.displayLarge),
                        const Text('years'),
                      ],
                    ),
                    const SizedBox(width: 24),
                    IconButton.filled(
                      onPressed: () => ref.read(checkupProvider.notifier).updateField('age', (age + 1).clamp(1, 110)),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text('Gender', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            PictogramSelector<String>(
              value: checkup.sex,
              items: const [
                PictogramOption(value: 'Male', label: AppStrings.male, icon: Icons.male_rounded),
                PictogramOption(value: 'Female', label: AppStrings.female, icon: Icons.female_rounded),
                PictogramOption(value: 'Other', label: AppStrings.other, icon: Icons.transgender_rounded),
              ],
              onChanged: (value) => ref.read(checkupProvider.notifier).updateField('sex', value),
            ),
            const SizedBox(height: 24),
            VoiceButton(
              isListening: _isListening,
              label: _isListening ? 'Listening…' : 'Use voice input',
              onTap: _toggleListening,
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/checkup/intro'),
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      ref.read(checkupProvider.notifier).nextStep();
                      context.go('/checkup/step2');
                    },
                    child: const Text(AppStrings.continueLabel),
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
