import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/dao/checkup_dao.dart';
import '../../../domain/entities/checkup.dart';
import '../../../services/llm_service.dart';
import '../../../services/rag_service.dart';
import '../../../services/voice_service.dart';
import '../../providers/ml_provider.dart';

class IntegrationTestScreen extends ConsumerStatefulWidget {
  const IntegrationTestScreen({super.key});

  @override
  ConsumerState<IntegrationTestScreen> createState() => _IntegrationTestScreenState();
}

class _IntegrationTestScreenState extends ConsumerState<IntegrationTestScreen> {
  final Map<String, ({bool ok, int ms, String note})> _results = {};

  Future<void> _run(String name, Future<String> Function() action) async {
    final stopwatch = Stopwatch()..start();
    try {
      final note = await action();
      setState(() {
        _results[name] = (ok: true, ms: stopwatch.elapsedMilliseconds, note: note);
      });
    } catch (error) {
      setState(() {
        _results[name] = (ok: false, ms: stopwatch.elapsedMilliseconds, note: '$error');
      });
    }
  }

  Future<void> _runAll() async {
    await _run('ONNX models load', () async {
      await ref.read(onnxRunnerProvider).loadModels();
      return 'Loaded';
    });
    await _run('Inference runs', () async {
      final result = await ref.read(calculateRiskUseCaseProvider).call(Checkup.empty());
      return '${result.length} results';
    });
    await _run('LLM generates response', () async {
      final llm = ref.read(llmServiceProvider);
      if (!llm.isAvailable) return 'Lite mode';
      final text = await llm.generate('Say hello in one sentence', maxTokens: 32);
      return text;
    });
    await _run('RAG retrieves snippets', () async {
      await ref.read(ragServiceProvider).initialize();
      final snippets = ref.read(ragServiceProvider).retrieve('diabetes sugar walking');
      return '${snippets.length} snippets';
    });
    await _run('DB reads/writes', () async {
      final dao = CheckupDao();
      await dao.insert(Checkup.empty());
      final all = await dao.getAll();
      return '${all.length} records';
    });
    await _run('TTS speaks', () async {
      await ref.read(voiceServiceProvider).speak('Test');
      return 'Spoke';
    });
    await _run('ASR listens', () async {
      final heard = await ref.read(voiceServiceProvider).listen(timeout: const Duration(seconds: 2));
      return heard ?? 'No speech';
    });
  }

  @override
  Widget build(BuildContext context) {
    final tests = <String, Future<String> Function()>{
      'ONNX models load': () async {
        await ref.read(onnxRunnerProvider).loadModels();
        return 'Loaded';
      },
      'Inference runs': () async {
        final result = await ref.read(calculateRiskUseCaseProvider).call(Checkup.empty());
        return '${result.length} results';
      },
      'LLM generates response': () async {
        final llm = ref.read(llmServiceProvider);
        if (!llm.isAvailable) return 'Lite mode';
        final text = await llm.generate('Say hello in one sentence', maxTokens: 32);
        return text;
      },
      'RAG retrieves snippets': () async {
        await ref.read(ragServiceProvider).initialize();
        final snippets = ref.read(ragServiceProvider).retrieve('diabetes sugar walking');
        return '${snippets.length} snippets';
      },
      'DB reads/writes': () async {
        final dao = CheckupDao();
        await dao.insert(Checkup.empty());
        final all = await dao.getAll();
        return '${all.length} records';
      },
      'TTS speaks': () async {
        await ref.read(voiceServiceProvider).speak('Test');
        return 'Spoke';
      },
      'ASR listens': () async {
        final heard = await ref.read(voiceServiceProvider).listen(timeout: const Duration(seconds: 2));
        return heard ?? 'No speech';
      },
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Integration tests')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          FilledButton(onPressed: _runAll, child: const Text('Run all')),
          const SizedBox(height: 16),
          for (final entry in tests.entries)
            Card(
              child: ListTile(
                leading: Icon((_results[entry.key]?.ok ?? false) ? Icons.check_circle : Icons.radio_button_unchecked, color: (_results[entry.key]?.ok ?? false) ? Colors.green : Colors.grey),
                title: Text(entry.key),
                subtitle: Text(_results[entry.key]?.note ?? 'Not run'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_results[entry.key] == null ? '--' : '${_results[entry.key]!.ms} ms'),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _run(entry.key, entry.value),
                      icon: const Icon(Icons.play_arrow_rounded),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
