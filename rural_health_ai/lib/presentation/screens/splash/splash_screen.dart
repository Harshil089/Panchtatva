import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/device_capability.dart';
import '../../../services/llm_service.dart';
import '../../../services/model_update_service.dart';
import '../../../services/rag_service.dart';
import '../../providers/language_provider.dart';
import '../../providers/ml_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  final List<String> _steps = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_bootstrap);
  }

  Future<void> _bootstrap() async {
    Future<void> mark(String step) async {
      if (!mounted) return;
      setState(() => _steps.add(step));
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }

    await mark('Loading health models... ✓');
    await ref.read(onnxRunnerProvider).loadModels();
    await mark('Preparing knowledge base... ✓');
    await ref.read(ragServiceProvider).initialize();
    await mark('Checking local AI... ✓');
    await ref.read(llmServiceProvider).initializeFromAssets();
    await mark('Scanning for model updates... ✓');
    final updates = await ModelUpdateService.instance.checkForLocalUpdates();
    if (updates.isNotEmpty && mounted) {
      final candidate = updates.first;
      final install = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('New health models found (v${candidate.version})'),
              content: Text(candidate.improvements),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Later'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Install now'),
                ),
              ],
            ),
          ) ??
          false;
      if (install) {
        await ModelUpdateService.instance.applyUpdate(candidate.zipPath);
      }
    }
    await mark('Loading preferences... ✓');

    final prefs = await SharedPreferences.getInstance();
    final capability = await DeviceCapability.assess();
    final prompted = prefs.getBool('llm_capability_prompted') ?? false;
    if (!prompted && mounted && !capability.hasEnoughStorage) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('AI assistant needs 2GB storage'),
          content: const Text('Download now? Local AI explanations work best when the offline model is available on device storage.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Download now'),
            ),
          ],
        ),
      );
      await prefs.setBool('llm_capability_prompted', true);
    }
    final onboardingComplete = prefs.getBool('onboarding_complete') ?? false;
    final hasLanguage = await ref.read(languageProvider.notifier).loadSavedLanguage();
    if (!mounted) return;
    if (!onboardingComplete) {
      context.go('/onboarding');
    } else {
      context.go(hasLanguage ? '/home' : '/language');
    }
  }

  @override
  Widget build(BuildContext context) {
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
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset('assets/logo/rural_health_logo.svg', width: 120, height: 120),
                const SizedBox(height: 20),
                const Text('Rural Health AI', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 8),
                const Text('Your health, in your hands', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 28),
                ..._steps.map((step) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(step, style: const TextStyle(color: Colors.white)),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
