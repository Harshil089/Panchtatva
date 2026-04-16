import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/device_capability.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/llm_service.dart';
import '../../../services/rag_service.dart';
import '../../providers/language_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1200), () async {
      final hasLanguage = await ref.read(languageProvider.notifier).loadSavedLanguage();
      await ref.read(ragServiceProvider).initialize();
      await ref.read(llmServiceProvider).initializeFromAssets();
      await _maybeShowDownloadDialog();
      if (mounted) {
        context.go(hasLanguage ? '/home' : '/language');
      }
    });
  }

  Future<void> _maybeShowDownloadDialog() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('llm_offer_seen') == true || !mounted) {
      return;
    }
    final capability = await DeviceCapability.assess();
    if (!mounted || capability.hasEnoughStorage) {
      await prefs.setBool('llm_offer_seen', true);
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final l10n = context.l10n;
        return AlertDialog(
          title: Text(l10n.appTitle),
          content: Text(l10n.downloadAiModel),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.later),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(context).pop();
                if (!mounted) {
                  return;
                }
                showDialog<void>(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(child: CircularProgressIndicator()),
                );
                await Future<void>.delayed(const Duration(seconds: 2));
                if (mounted) {
                  Navigator.of(context).pop();
                }
              },
              child: Text(l10n.downloadNow),
            ),
          ],
        );
      },
    );
    await prefs.setBool('llm_offer_seen', true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.brandPrimary, AppColors.brandSecondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.health_and_safety, size: 46, color: Colors.white),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.appTitle,
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
