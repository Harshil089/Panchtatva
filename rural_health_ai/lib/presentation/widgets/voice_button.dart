import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../services/voice_service.dart';

class VoiceButton extends ConsumerStatefulWidget {
  const VoiceButton({
    required this.onListenResult,
    this.label,
    this.timeout = const Duration(seconds: 8),
    super.key,
  });

  final String? label;
  final Duration timeout;
  final ValueChanged<String> onListenResult;

  @override
  ConsumerState<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends ConsumerState<VoiceButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  String? _transcription;
  bool _isListening = false;

  Future<void> _listen() async {
    if (_isListening) {
      return;
    }
    setState(() {
      _isListening = true;
      _transcription = null;
    });
    final transcript = await ref.read(voiceServiceProvider).listen(timeout: widget.timeout);
    if (!mounted) {
      return;
    }
    setState(() {
      _isListening = false;
      _transcription = transcript;
    });
    if (transcript != null && transcript.isNotEmpty) {
      widget.onListenResult(transcript);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isListening = _isListening;

    return GestureDetector(
      onTap: _listen,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final ripple = isListening ? 1 + (_controller.value * 0.18) : 1.0;
          return Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  if (isListening)
                    Transform.scale(
                      scale: ripple,
                      child: Container(
                        width: 98,
                        height: 98,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.riskHigh.withOpacity(0.18),
                        ),
                      ),
                    ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: isListening ? AppColors.riskHigh : Colors.grey.shade400,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.mic, color: Colors.white, size: 32),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(widget.label ?? l10n.voicePrompt, style: Theme.of(context).textTheme.bodyMedium),
              if (_transcription != null && _transcription!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(_transcription!, textAlign: TextAlign.center),
              ] else if (isListening) ...[
                const SizedBox(height: 8),
                Text(l10n.listening),
              ],
            ],
          );
        },
      ),
    );
  }
}
