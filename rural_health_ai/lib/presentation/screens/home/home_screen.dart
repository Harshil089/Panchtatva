import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/voice_service.dart';
import '../../providers/language_provider.dart';
import '../../widgets/offline_badge.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _versionTapCount = 0;

  Future<void> _showAbout() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About'),
        content: GestureDetector(
          onTap: () {
            _versionTapCount += 1;
            if (_versionTapCount >= 5) {
              Navigator.of(context).pop();
              this.context.go('/dev/integration');
            }
          },
          child: const Text('Panchtatva Rural Health AI\nVersion 1.0.0'),
        ),
      ),
    );
    _versionTapCount = 0;
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(languageProvider);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 12), child: Center(child: OfflineBadge())),
        ],
        leading: IconButton(
          onPressed: () => context.go('/household'),
          icon: const Icon(Icons.groups_rounded),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0),
          child: const SizedBox.shrink(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.brandPrimary,
        onPressed: () => ref.read(voiceServiceProvider).speak(l10n.startCheckupPrompt, lang: selectedLanguage.ttsCode),
        icon: const Icon(Icons.mic, color: Colors.white),
        label: Text(l10n.voice, style: const TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              l10n.welcomeGreeting,
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            Text(
              selectedLanguage.label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),
            _HomeActionCard(
              title: l10n.newCheckup,
              subtitle: l10n.checkupIntroBody,
              icon: Icons.favorite_rounded,
              color: AppColors.riskLowBg,
              onTap: () => context.go('/checkup/intro'),
            ),
            const SizedBox(height: 18),
            _HomeActionCard(
              title: l10n.myReports,
              subtitle: l10n.report,
              icon: Icons.assignment_rounded,
              color: AppColors.riskMediumBg,
              onTap: () => context.go('/report/latest'),
            ),
            const SizedBox(height: 18),
            _HomeActionCard(
              title: l10n.healthTips,
              subtitle: l10n.askHealthQuestion,
              icon: Icons.lightbulb_rounded,
              color: AppColors.riskHighBg,
              onTap: () => context.go('/faq'),
            ),
            const SizedBox(height: 18),
            _HomeActionCard(
              title: 'Campaign mode',
              subtitle: 'Rapid village screening workflow',
              icon: Icons.how_to_reg_rounded,
              color: AppColors.neutral100,
              onTap: () => context.go('/campaign'),
            ),
            const SizedBox(height: 24),
            Center(
              child: TextButton.icon(
                onPressed: _showAbout,
                icon: const Icon(Icons.info_outline),
                label: const Text('About'),
              ),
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
