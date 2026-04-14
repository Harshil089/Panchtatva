import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../providers/checkup_provider.dart';

class CheckupIntroScreen extends ConsumerWidget {
  const CheckupIntroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkup')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Five-step guided screening', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 16),
            const Text(
              'Capture demographics, body measures, vitals, lifestyle markers, and symptoms. The app then runs offline multi-disease risk scoring.',
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  ref.read(checkupProvider.notifier).resetCheckup();
                  context.go('/checkup/step1');
                },
                child: const Text(AppStrings.newCheckup),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
