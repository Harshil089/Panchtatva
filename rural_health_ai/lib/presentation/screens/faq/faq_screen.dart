import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ml/prompt_templates.dart';
import '../../../services/llm_service.dart';
import '../../../services/rag_service.dart';
import '../../../services/voice_service.dart';
import '../../providers/language_provider.dart';
import '../../widgets/voice_button.dart';

class FaqScreen extends ConsumerStatefulWidget {
  const FaqScreen({super.key});

  @override
  ConsumerState<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends ConsumerState<FaqScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _answer;
  bool _loading = false;
  List<String> _sources = const [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(ragServiceProvider).initialize());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submitQuestion(String question) async {
    if (question.trim().isEmpty) {
      return;
    }
    setState(() {
      _loading = true;
      _answer = null;
      _sources = const [];
    });

    final rag = ref.read(ragServiceProvider);
    final llm = ref.read(llmServiceProvider);
    final snippets = rag.retrieve(question, topK: 3);
    final context = rag.buildContext(snippets);

    String answer;
    if (llm.isAvailable) {
      final prompt = PromptTemplates.buildFaq(question: question, ragSnippets: context);
      answer = await llm.generate(prompt, maxTokens: 192);
    } else {
      answer = snippets.map((snippet) => snippet.text).join('\n\n');
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _loading = false;
      _answer = answer;
      _sources = snippets.map((snippet) => '${snippet.disease}/${snippet.topic}').toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = ref.watch(languageProvider);
    final suggestions = const [
      'Why is anemia dangerous?',
      'How do I know if I have diabetes?',
      'What foods help with high blood pressure?',
      'Can anemia affect my baby?',
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.askHealthQuestion)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: l10n.askAnything,
              suffixIcon: IconButton(
                onPressed: () => _submitQuestion(_controller.text),
                icon: const Icon(Icons.send_rounded),
              ),
            ),
            minLines: 2,
            maxLines: 3,
            onSubmitted: _submitQuestion,
          ),
          const SizedBox(height: 20),
          VoiceButton(
            onListenResult: (text) {
              _controller.text = text;
              _submitQuestion(text);
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions
                .map(
                  (item) => ActionChip(
                    label: Text(item),
                    onPressed: () {
                      _controller.text = item;
                      _submitQuestion(item);
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 24),
          if (_loading)
            Container(
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: AppColors.neutral100,
              ),
              alignment: Alignment.center,
              child: const CircularProgressIndicator(),
            ),
          if (!_loading && _answer != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_answer!, style: Theme.of(context).textTheme.bodyLarge),
                    if (_sources.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _sources
                            .map((item) => Chip(label: Text(item)))
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => ref.read(voiceServiceProvider).speak(_answer!, lang: lang.ttsCode),
                      icon: const Icon(Icons.volume_up_rounded),
                      label: Text(l10n.speak),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text(
            l10n.awarenessDisclaimer,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
