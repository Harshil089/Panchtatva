import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/language_provider.dart';
import '../../widgets/offline_badge.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final FlutterTts _tts = FlutterTts();

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(languageProvider);
    final greeting = ref.read(languageProvider.notifier).welcomeGreeting;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appTitle),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Center(child: OfflineBadge()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.brandPrimary,
        onPressed: () => _tts.speak(AppStrings.startCheckupPrompt),
        icon: const Icon(Icons.mic, color: Colors.white),
        label: const Text('Voice', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              greeting,
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Selected language: $selectedLanguage',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),
            _HomeActionCard(
              title: AppStrings.newCheckup,
              subtitle: 'Start a step-by-step screening visit',
              icon: Icons.favorite_rounded,
              color: AppColors.riskLowBg,
              onTap: () => context.go('/checkup/intro'),
            ),
            const SizedBox(height: 18),
            _HomeActionCard(
              title: AppStrings.myReports,
              subtitle: 'Review saved risk summaries and checkup history',
              icon: Icons.assignment_rounded,
              color: AppColors.riskMediumBg,
              onTap: () => context.go('/results'),
            ),
            const SizedBox(height: 18),
            _HomeActionCard(
              title: AppStrings.healthTips,
              subtitle: 'Open prevention guidance and behavior coaching',
              icon: Icons.lightbulb_rounded,
              color: AppColors.riskHighBg,
              onTap: () => context.go('/simulation'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeActionCard extends StatelessWidget {
  const _HomeActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white,
              child: Icon(icon, color: AppColors.neutral900, size: 30),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}
