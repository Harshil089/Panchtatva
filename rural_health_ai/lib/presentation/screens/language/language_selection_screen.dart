import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../providers/language_provider.dart';

class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(languageProvider);
    final l10n = context.l10n;

    final cards = [
      _LanguageCardData(
        code: 'en',
        title: l10n.english,
        sample: l10n.sampleEnglish,
        colors: const [Color(0xFF1565C0), Color(0xFF64B5F6)],
      ),
      _LanguageCardData(
        code: 'hi',
        title: l10n.hindi,
        sample: l10n.sampleHindi,
        colors: const [Color(0xFFFF8F00), Color(0xFFFFD180)],
      ),
      _LanguageCardData(
        code: 'mr',
        title: l10n.marathi,
        sample: l10n.sampleMarathi,
        colors: const [Color(0xFF6A1B9A), Color(0xFFCE93D8)],
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.chooseLanguage)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            ...cards.map(
              (card) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _AnimatedLanguageCard(
                  data: card,
                  selected: selected.code == card.code,
                  onTap: () async {
                    await ref.read(languageProvider.notifier).select(card.code);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.languageSet)),
                      );
                      context.go('/home');
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedLanguageCard extends StatelessWidget {
  const _AnimatedLanguageCard({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _LanguageCardData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.02 : 1.0,
      duration: const Duration(milliseconds: 220),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: data.colors),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.brandPrimary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white.withOpacity(0.22),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      data.sample,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.9)),
                    ),
                  ],
                ),
              ),
              if (selected) const Icon(Icons.check_circle, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageCardData {
  const _LanguageCardData({
    required this.code,
    required this.title,
    required this.sample,
    required this.colors,
  });

  final String code;
  final String title;
  final String sample;
  final List<Color> colors;
}
