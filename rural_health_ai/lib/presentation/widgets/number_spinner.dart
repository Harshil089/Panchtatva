import 'dart:async';

import 'package:flutter/material.dart';

class NumberSpinner extends StatefulWidget {
  const NumberSpinner({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.min,
    required this.max,
    this.step = 1,
    this.displayFormatter,
    super.key,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final double step;
  final String Function(double value)? displayFormatter;

  @override
  State<NumberSpinner> createState() => _NumberSpinnerState();
}

class _NumberSpinnerState extends State<NumberSpinner> {
  Timer? _repeatTimer;

  void _change(double delta) {
    final next = (widget.value + delta).clamp(widget.min, widget.max);
    widget.onChanged(next);
  }

  void _startRepeating(double delta) {
    _repeatTimer?.cancel();
    _repeatTimer = Timer.periodic(const Duration(milliseconds: 120), (_) => _change(delta));
  }

  void _stopRepeating() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  @override
  void dispose() {
    _stopRepeating();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final display = widget.displayFormatter?.call(widget.value) ?? widget.value.round().toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Theme.of(context).cardColor,
          ),
          child: Row(
            children: [
              _SpinnerButton(
                icon: Icons.remove,
                onTap: () => _change(-widget.step),
                onLongPressStart: () => _startRepeating(-widget.step),
                onLongPressEnd: _stopRepeating,
              ),
              Expanded(
                child: Center(
                  child: Text(display, style: Theme.of(context).textTheme.headlineMedium),
                ),
              ),
              _SpinnerButton(
                icon: Icons.add,
                onTap: () => _change(widget.step),
                onLongPressStart: () => _startRepeating(widget.step),
                onLongPressEnd: _stopRepeating,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SpinnerButton extends StatelessWidget {
  const _SpinnerButton({
    required this.icon,
    required this.onTap,
    required this.onLongPressStart,
    required this.onLongPressEnd,
  });

  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback onLongPressStart;
  final VoidCallback onLongPressEnd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) => onLongPressStart(),
      onLongPressEnd: (_) => onLongPressEnd(),
      child: IconButton.filledTonal(
        onPressed: onTap,
        icon: Icon(icon),
      ),
    );
  }
}
