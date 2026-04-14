import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class StepProgressBar extends StatelessWidget {
  const StepProgressBar({
    required this.currentStep,
    required this.totalSteps,
    super.key,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Step $currentStep of $totalSteps'),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: currentStep / totalSteps,
          minHeight: 10,
          borderRadius: BorderRadius.circular(10),
          backgroundColor: AppColors.neutral100,
          color: AppColors.brandPrimary,
        ),
      ],
    );
  }
}
