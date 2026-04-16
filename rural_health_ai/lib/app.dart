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
import 'presentation/screens/ocr/ocr_screen.dart';
import 'presentation/screens/campaign/campaign_screen.dart';
import 'presentation/screens/dev/integration_test_screen.dart';
import 'presentation/screens/language/language_selection_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';
import 'presentation/screens/results/explanation_screen.dart';
import 'presentation/screens/results/report_screen.dart';
import 'presentation/screens/results/results_screen.dart';
import 'presentation/screens/simulation/simulation_screen.dart';
import 'presentation/screens/splash/splash_screen.dart';

CustomTransitionPage<void> _fadePage(Widget child, GoRouterState state) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
  );
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', pageBuilder: (_, state) => _fadePage(const SplashScreen(), state)),
    GoRoute(path: '/onboarding', pageBuilder: (_, state) => _fadePage(const OnboardingScreen(), state)),
    GoRoute(path: '/language', pageBuilder: (_, state) => _fadePage(const LanguageSelectionScreen(), state)),
    GoRoute(path: '/home', pageBuilder: (_, state) => _fadePage(const HomeScreen(), state)),
    GoRoute(path: '/faq', pageBuilder: (_, state) => _fadePage(const FaqScreen(), state)),
    GoRoute(path: '/ocr', pageBuilder: (_, state) => _fadePage(const OcrScreen(), state)),
    GoRoute(path: '/campaign', pageBuilder: (_, state) => _fadePage(const CampaignScreen(), state)),
    GoRoute(path: '/dev/integration', pageBuilder: (_, state) => _fadePage(const IntegrationTestScreen(), state)),
    ShellRoute(
      builder: (_, __, child) => CheckupProviderScope(child: child),
      routes: [
        GoRoute(path: '/checkup', redirect: (_, __) => '/checkup/intro'),
        GoRoute(path: '/checkup/intro', pageBuilder: (_, state) => _fadePage(const CheckupIntroScreen(), state)),
        GoRoute(path: '/checkup/step/1', pageBuilder: (_, state) => _fadePage(const Step1BasicInfoScreen(), state)),
        GoRoute(path: '/checkup/step/2', pageBuilder: (_, state) => _fadePage(const Step2BodyMeasuresScreen(), state)),
        GoRoute(path: '/checkup/step/3', pageBuilder: (_, state) => _fadePage(const Step3VitalsScreen(), state)),
        GoRoute(path: '/checkup/step/4', pageBuilder: (_, state) => _fadePage(const Step4LifestyleScreen(), state)),
        GoRoute(path: '/checkup/step/5', pageBuilder: (_, state) => _fadePage(const Step5SymptomsScreen(), state)),
        GoRoute(path: '/checkup/results', pageBuilder: (_, state) => _fadePage(const ResultsScreen(), state)),
        GoRoute(
          path: '/checkup/results/explain/:disease',
          pageBuilder: (_, state) => _fadePage(ExplanationScreen(disease: state.pathParameters['disease'] ?? ''), state),
        ),
        GoRoute(path: '/checkup/simulation', pageBuilder: (_, state) => _fadePage(const SimulationScreen(), state)),
      ],
    ),
    GoRoute(path: '/household', pageBuilder: (_, state) => _fadePage(const HouseholdScreen(), state)),
    GoRoute(
      path: '/report/:checkupId',
      pageBuilder: (_, state) => _fadePage(ReportScreen(checkupId: state.pathParameters['checkupId'] ?? 'latest'), state),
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
