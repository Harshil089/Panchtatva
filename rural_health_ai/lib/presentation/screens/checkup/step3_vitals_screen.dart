import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/voice_service.dart';
import '../../providers/checkup_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/number_spinner.dart';
import '../../widgets/step_progress_bar.dart';
import '../../widgets/voice_button.dart';

class Step3VitalsScreen extends ConsumerStatefulWidget {
  const Step3VitalsScreen({super.key});

  @override
  ConsumerState<Step3VitalsScreen> createState() => _Step3VitalsScreenState();
}

class _Step3VitalsScreenState extends ConsumerState<Step3VitalsScreen> {
  late bool _hasBp;
  late bool _hasGlucose;
  late bool _hasHemoglobin;
  late double _systolic;
  late double _diastolic;
  late double _glucose;
  late double _hemoglobin;

  @override
  void initState() {
    super.initState();
    final checkup = ref.read(checkupProvider).checkupData;
    _hasBp = checkup.systolicBP != null || checkup.diastolicBP != null;
    _hasGlucose = checkup.glucose != null;
    _hasHemoglobin = checkup.hemoglobin != null;
    _systolic = checkup.systolicBP ?? 120;
    _diastolic = checkup.diastolicBP ?? 80;
    _glucose = checkup.glucose ?? 100;
    _hemoglobin = checkup.hemoglobin ?? 12;
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakQuestion());
  }

  Future<void> _speakQuestion() async {
    final l10n = context.l10n;
    final lang = ref.read(languageProvider);
    await ref.read(voiceServiceProvider).speak(l10n.step3Question, lang: lang.ttsCode);
  }

  bool get _canContinue {
    final bpOkay = !_hasBp || (_systolic >= 60 && _diastolic >= 40);
    final glucoseOkay = !_hasGlucose || _glucose >= 50;
    final hemoglobinOkay = !_hasHemoglobin || _hemoglobin >= 4;
    return bpOkay && glucoseOkay && hemoglobinOkay;
  }

  void _saveAndContinue() {
    final notifier = ref.read(checkupProvider.notifier);
    notifier.updateField('systolicBP', _hasBp ? _systolic : null);
    notifier.updateField('diastolicBP', _hasBp ? _diastolic : null);
    notifier.updateField('glucose', _hasGlucose ? _glucose : null);
    notifier.updateField('hemoglobin', _hasHemoglobin ? _hemoglobin : null);
    notifier.nextStep();
    context.go('/checkup/step/4');
  }

  void _showInfo(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.ok)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final checkup = ref.watch(checkupProvider).checkupData;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bloodPressure),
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
            const StepProgressBar(currentStep: 3, totalSteps: 5),
            const SizedBox(height: 24),
            Text(l10n.step3Question, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            _ToggleSection(
              title: l10n.bloodPressure,
              enabled: _hasBp,
              onChanged: (value) => setState(() => _hasBp = value),
              onInfo: () => _showInfo(l10n.bloodPressure, l10n.bloodPressureInfo),
              child: Column(
                children: [
                  NumberSpinner(
                    label: _inferredLabel(l10n.systolic, checkup.inferredFields['systolicBP'] == true, l10n),
                    value: _systolic,
                    min: 60,
                    max: 240,
                    onChanged: (value) => setState(() => _systolic = value),
                  ),
                  const SizedBox(height: 12),
                  NumberSpinner(
                    label: _inferredLabel(l10n.diastolic, checkup.inferredFields['diastolicBP'] == true, l10n),
                    value: _diastolic,
                    min: 40,
                    max: 160,
                    onChanged: (value) => setState(() => _diastolic = value),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () => _showInfo(l10n.scanFromDevice, l10n.ocrStub),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: Text(l10n.scanFromDevice),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _ToggleSection(
              title: l10n.glucose,
              enabled: _hasGlucose,
              onChanged: (value) => setState(() => _hasGlucose = value),
              onInfo: () => _showInfo(l10n.glucose, l10n.glucoseInfo),
              child: NumberSpinner(
                label: _inferredLabel('${l10n.glucose} (mg/dL)', checkup.inferredFields['glucose'] == true, l10n),
                value: _glucose,
                min: 50,
                max: 600,
                onChanged: (value) => setState(() => _glucose = value),
              ),
            ),
            const SizedBox(height: 16),
            _ToggleSection(
              title: l10n.hemoglobin,
              enabled: _hasHemoglobin,
              onChanged: (value) => setState(() => _hasHemoglobin = value),
              onInfo: () => _showInfo(l10n.hemoglobin, l10n.hemoglobinInfo),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${l10n.hemoglobin}: ${_hemoglobin.toStringAsFixed(1)} g/dL'),
                  if (checkup.inferredFields['hemoglobin'] == true)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Tooltip(
                        message: l10n.betterAccuracyHint,
                        child: Text('${l10n.estimatedValue}*', style: Theme.of(context).textTheme.bodySmall),
                      ),
                    ),
                  Slider(
                    min: 4,
                    max: 20,
                    value: _hemoglobin.clamp(4, 20),
                    onChanged: (value) => setState(() => _hemoglobin = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            VoiceButton(
              onListenResult: (transcript) {
                final yesNo = VoiceParser.parseYesNo(transcript);
                final numbers = RegExp(r'(\d+(?:\.\d+)?)').allMatches(transcript).map((e) => double.parse(e.group(1)!)).toList();
                if (yesNo == false) {
                  setState(() {
                    _hasBp = false;
                    _hasGlucose = false;
                    _hasHemoglobin = false;
                  });
                } else {
                  if (numbers.length >= 2) {
                    setState(() {
                      _hasBp = true;
                      _systolic = numbers[0];
                      _diastolic = numbers[1];
                    });
                  }
                  if (numbers.length >= 3) {
                    setState(() {
                      _hasGlucose = true;
                      _glucose = numbers[2];
                    });
                  }
                  if (numbers.length >= 4) {
                    setState(() {
                      _hasHemoglobin = true;
                      _hemoglobin = numbers[3];
                    });
                  }
                }
              },
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _hasBp = false;
                    _hasGlucose = false;
                    _hasHemoglobin = false;
                  });
                  _saveAndContinue();
                },
                child: Text(l10n.skipIfUnavailable),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go('/checkup/step/2'),
                    child: Text(l10n.backLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _canContinue ? _saveAndContinue : null,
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

  String _inferredLabel(String base, bool inferred, AppLocalizations l10n) {
    return inferred ? '$base *' : base;
  }
}

class _ToggleSection extends StatelessWidget {
  const _ToggleSection({
    required this.title,
    required this.enabled,
    required this.onChanged,
    required this.onInfo,
    required this.child,
  });

  final String title;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final VoidCallback onInfo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
              IconButton(onPressed: onInfo, icon: const Icon(Icons.info_outline)),
              Switch(value: enabled, onChanged: onChanged),
            ],
          ),
          if (enabled) child,
        ],
      ),
    );
  }
}
