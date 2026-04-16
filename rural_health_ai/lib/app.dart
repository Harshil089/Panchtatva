import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'presentation/providers/language_provider.dart';
import 'presentation/screens/checkup/checkup_intro_screen.dart';
import 'presentation/screens/checkup/checkup_provider_scope.dart';
import 'presentation/screens/checkup/step1_basic_info_screen.dart';
import 'presentation/screens/checkup/step2_body_measures_screen.dart';
import 'presentation/screens/checkup/step3_vitals_screen.dart';
import 'presentation/screens/checkup/step4_lifestyle_screen.dart';
import 'presentation/screens/checkup/step5_symptoms_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/household/household_screen.dart';
import 'presentation/screens/faq/faq_screen.dart';
import 'presentation/screens/language/language_selection_screen.dart';
import 'presentation/screens/results/explanation_screen.dart';
import 'presentation/screens/results/report_screen.dart';
import 'presentation/screens/results/results_screen.dart';
import 'presentation/screens/simulation/simulation_screen.dart';
import 'presentation/screens/splash/splash_screen.dart';

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/language', builder: (_, __) => const LanguageSelectionScreen()),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/faq', builder: (_, __) => const FaqScreen()),
    ShellRoute(
      builder: (_, __, child) => CheckupProviderScope(child: child),
      routes: [
        GoRoute(path: '/checkup', redirect: (_, __) => '/checkup/intro'),
        GoRoute(path: '/checkup/intro', builder: (_, __) => const CheckupIntroScreen()),
        GoRoute(path: '/checkup/step/1', builder: (_, __) => const Step1BasicInfoScreen()),
        GoRoute(path: '/checkup/step/2', builder: (_, __) => const Step2BodyMeasuresScreen()),
        GoRoute(path: '/checkup/step/3', builder: (_, __) => const Step3VitalsScreen()),
        GoRoute(path: '/checkup/step/4', builder: (_, __) => const Step4LifestyleScreen()),
        GoRoute(path: '/checkup/step/5', builder: (_, __) => const Step5SymptomsScreen()),
        GoRoute(path: '/checkup/results', builder: (_, __) => const ResultsScreen()),
        GoRoute(
          path: '/checkup/results/explain/:disease',
          builder: (_, state) => ExplanationScreen(disease: state.pathParameters['disease'] ?? ''),
        ),
        GoRoute(path: '/checkup/simulation', builder: (_, __) => const SimulationScreen()),
      ],
    ),
    GoRoute(path: '/household', builder: (_, __) => const HouseholdScreen()),
    GoRoute(
      path: '/report/:checkupId',
      builder: (_, state) => ReportScreen(checkupId: state.pathParameters['checkupId'] ?? 'latest'),
    ),
  ],
);

class RuralHealthAiApp extends ConsumerWidget {
  const RuralHealthAiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.lightTheme,
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
    );
  }
}
