import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class VoiceButton extends StatefulWidget {
  const VoiceButton({
    required this.label,
    required this.onTap,
    this.isListening = false,
    super.key,
  });

  final String label;
  final bool isListening;
  final VoidCallback onTap;

  @override
  State<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends State<VoiceButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final scale = widget.isListening ? 1 + (_controller.value * 0.08) : 1.0;
          return Transform.scale(
            scale: scale,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.brandPrimary,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.brandPrimary.withOpacity(widget.isListening ? 0.28 : 0.12),
                    blurRadius: 18,
                    spreadRadius: widget.isListening ? 3 : 0,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.mic, color: Colors.white),
                  const SizedBox(width: 10),
                  Text(widget.label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
