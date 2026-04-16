import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/platform/platform_channels.dart';
import '../core/utils/device_capability.dart';
import '../domain/entities/checkup.dart';
import '../domain/entities/risk_result.dart';
import '../ml/prompt_templates.dart';

final llmServiceProvider = Provider<LlmService>((ref) => LlmService.instance);

class LlmService {
  LlmService._();

  static final LlmService instance = LlmService._();

  bool _isAvailable = false;
  bool _initialized = false;
  String? _modelPath;
  DeviceCapability? _capability;

  bool get isAvailable => _isAvailable;

  Future<void> initialize(String modelPath) async {
    try {
      _capability ??= await DeviceCapability.assess();
      if (!(_capability?.hasEnoughRAMForLLM ?? false)) {
        _isAvailable = false;
        return;
      }

      final file = File(modelPath);
      if (!await file.exists()) {
        _isAvailable = false;
        return;
      }

      await PlatformChannels.llm.invokeMethod<Object?>('init', {
        'modelPath': modelPath,
        'nCtx': 512,
        'nThreads': (_capability?.cpuCores ?? 2).clamp(1, 4),
      });

      _modelPath = modelPath;
      _initialized = true;
      _isAvailable = true;
    } catch (_) {
      _initialized = false;
      _isAvailable = false;
    }
  }

  Future<void> initializeFromAssets() async {
    final support = await getApplicationSupportDirectory();
    final modelFile = File(p.join(support.path, 'rural_health_q4.gguf'));
    if (!await modelFile.exists()) {
      final data = await rootBundle.load('assets/models/rural_health_q4.gguf');
      await modelFile.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
    }
    await initialize(modelFile.path);
  }

  Future<String> generate(String prompt, {int maxTokens = 256}) async {
    if (!_initialized || !_isAvailable || _modelPath == null) {
      throw StateError('LLM is not available');
    }
    final response = await PlatformChannels.llm.invokeMethod<String>('generate', {
      'prompt': prompt,
      'maxTokens': maxTokens,
      'temperature': 0.1,
    });
    return response?.trim() ?? '';
  }

  Future<String> generateExplanation(
    RiskResult risk,
    Checkup checkup,
    List<String> ragSnippets,
  ) {
    final prompt = PromptTemplates.buildExplanation(
      risk: risk,
      checkup: checkup,
      ragSnippets: ragSnippets.join('\n'),
    );
    return generate(prompt);
  }

  Future<List<String>> generateRecommendations(List<RiskResult> risks, Checkup checkup) async {
    final prompt = PromptTemplates.buildRecommendations(risks: risks, checkup: checkup);
    final raw = await generate(prompt, maxTokens: 160);
    return raw
        .split(RegExp(r'\n+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map((line) => line.replaceFirst(RegExp(r'^\d+\.\s*'), ''))
        .where((line) => line.isNotEmpty)
        .take(3)
        .toList();
  }
}
