import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../providers/language_provider.dart';

class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(languageProvider);
    const options = ['English', 'Hindi', 'Gujarati'];

    return Scaffold(
      appBar: AppBar(title: const Text('Choose language')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            ...options.map(
              (language) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ListTile(
                  tileColor: selected == language ? AppColors.riskLowBg : AppColors.neutral0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: Text(language),
                  trailing: selected == language ? const Icon(Icons.check_circle) : null,
                  onTap: () => ref.read(languageProvider.notifier).select(language),
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => context.go('/home'),
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
