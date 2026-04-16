import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../providers/checkup_provider.dart';

class CheckupIntroScreen extends ConsumerWidget {
  const CheckupIntroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.newCheckup)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.checkupIntroTitle, style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 16),
            Text(l10n.checkupIntroBody),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  ref.read(checkupProvider.notifier).resetCheckup();
                  context.go('/checkup/step/1');
                },
                child: Text(l10n.newCheckup),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
