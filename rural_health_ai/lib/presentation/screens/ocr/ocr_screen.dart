import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ml/ocr_extractor.dart';
import '../../providers/checkup_provider.dart';

class OcrScreen extends ConsumerStatefulWidget {
  const OcrScreen({super.key});

  @override
  ConsumerState<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends ConsumerState<OcrScreen> {
  CameraController? _cameraController;
  bool _processing = false;
  OcrExtractedValues? _values;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;
    _cameraController = CameraController(cameras.first, ResolutionPreset.medium, enableAudio: false);
    await _cameraController!.initialize();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _captureAndProcess() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    setState(() => _processing = true);
    final file = await _cameraController!.takePicture();
    final recognizer = TextRecognizer();
    final input = InputImage.fromFile(File(file.path));
    final recognized = await recognizer.processImage(input);
    await recognizer.close();
    final values = const OcrExtractor().extract(recognized.text);
    if (!mounted) return;
    setState(() {
      _processing = false;
      _values = values;
    });
  }

  void _useValues() {
    final notifier = ref.read(checkupProvider.notifier);
    final values = _values;
    if (values == null) return;
    if (values.glucose != null) notifier.updateField('glucose', values.glucose);
    if (values.hemoglobin != null) notifier.updateField('hemoglobin', values.hemoglobin);
    if (values.systolicBP != null) notifier.updateField('systolicBP', values.systolicBP);
    if (values.diastolicBP != null) notifier.updateField('diastolicBP', values.diastolicBP);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final values = _values;
    return Scaffold(
      appBar: AppBar(title: const Text('Scan lab report')),
      body: _processing
          ? Stack(
              children: [
                const Center(child: Text('Reading your report...')),
                Align(
                  alignment: Alignment.center,
                  child: Container(height: 2, color: Colors.greenAccent),
                ),
              ],
            )
          : Column(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_cameraController != null && _cameraController!.value.isInitialized)
                        CameraPreview(_cameraController!)
                      else
                        const Center(child: CircularProgressIndicator()),
                      Center(
                        child: Container(
                          width: 280,
                          height: 380,
                          decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 3)),
                          alignment: Alignment.topCenter,
                          child: const Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: Text('Place lab report inside frame', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      FilledButton.icon(
                        onPressed: _captureAndProcess,
                        icon: const Icon(Icons.camera_alt_rounded),
                        label: const Text('Capture'),
                      ),
                      if (values != null) ...[
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Found in report:'),
                                if (values.glucose != null) _ValueRow('Glucose', values.glucose!, 50, 600),
                                if (values.hemoglobin != null) _ValueRow('Hemoglobin', values.hemoglobin!, 4, 20),
                                if (values.systolicBP != null && values.diastolicBP != null)
                                  _ValueRow('Blood Pressure', values.systolicBP!, 60, 220, suffix: '/${values.diastolicBP!.toStringAsFixed(0)}'),
                                if (values.isEmpty) const Text('No values detected. Please enter manually.'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(onPressed: values.isEmpty ? null : _useValues, child: const Text('Use these values')),
                        TextButton(onPressed: () => context.pop(), child: const Text('Enter manually instead')),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow(this.label, this.value, this.min, this.max, {this.suffix = ''});

  final String label;
  final double value;
  final double min;
  final double max;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final valid = value >= min && value <= max;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(valid ? Icons.check_circle : Icons.warning_amber_rounded, color: valid ? Colors.green : Colors.amber),
      title: Text(label),
      subtitle: Text('${value.toStringAsFixed(1)}$suffix'),
    );
  }
}
