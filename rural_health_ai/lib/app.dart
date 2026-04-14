import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/constants/app_text_styles.dart';
import 'presentation/screens/checkup/checkup_intro_screen.dart';
import 'presentation/screens/checkup/checkup_provider_scope.dart';
import 'presentation/screens/checkup/step1_basic_info_screen.dart';
import 'presentation/screens/checkup/step2_body_measures_screen.dart';
import 'presentation/screens/checkup/step3_vitals_screen.dart';
import 'presentation/screens/checkup/step4_lifestyle_screen.dart';
import 'presentation/screens/checkup/step5_symptoms_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/household/household_screen.dart';
import 'presentation/screens/language/language_selection_screen.dart';
import 'presentation/screens/results/explanation_screen.dart';
import 'presentation/screens/results/results_screen.dart';
import 'presentation/screens/simulation/simulation_screen.dart';
import 'presentation/screens/splash/splash_screen.dart';

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/language', builder: (_, __) => const LanguageSelectionScreen()),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(
      path: '/checkup/intro',
      builder: (_, __) => const CheckupProviderScope(child: CheckupIntroScreen()),
    ),
    GoRoute(
      path: '/checkup/step1',
      builder: (_, __) => const CheckupProviderScope(child: Step1BasicInfoScreen()),
    ),
    GoRoute(
      path: '/checkup/step2',
      builder: (_, __) => const CheckupProviderScope(child: Step2BodyMeasuresScreen()),
    ),
    GoRoute(
      path: '/checkup/step3',
      builder: (_, __) => const CheckupProviderScope(child: Step3VitalsScreen()),
    ),
    GoRoute(
      path: '/checkup/step4',
      builder: (_, __) => const CheckupProviderScope(child: Step4LifestyleScreen()),
    ),
    GoRoute(
      path: '/checkup/step5',
      builder: (_, __) => const CheckupProviderScope(child: Step5SymptomsScreen()),
    ),
    GoRoute(path: '/results', builder: (_, __) => const ResultsScreen()),
    GoRoute(path: '/explanation', builder: (_, __) => const ExplanationScreen()),
    GoRoute(path: '/simulation', builder: (_, __) => const SimulationScreen()),
    GoRoute(path: '/household', builder: (_, __) => const HouseholdScreen()),
  ],
);

class RuralHealthAiApp extends StatelessWidget {
  const RuralHealthAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appTitle,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.brandPrimary,
          primary: AppColors.brandPrimary,
          secondary: AppColors.brandSecondary,
        ),
        scaffoldBackgroundColor: AppColors.neutral50,
        textTheme: AppTextStyles.textTheme,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.neutral0,
          foregroundColor: AppColors.neutral900,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: AppColors.neutral0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
