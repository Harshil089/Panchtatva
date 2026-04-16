import '../domain/entities/checkup.dart';
import '../domain/entities/recommendation.dart';
import '../domain/entities/risk_result.dart';

class RecommendationEngine {
  const RecommendationEngine();

  Map<String, List<Recommendation>> generate(List<RiskResult> results, Checkup checkup) {
    final map = <String, List<Recommendation>>{};

    for (final result in results) {
      final recs = <Recommendation>[];
      final bmi = checkup.bmi ?? 0;
      final sedentary = (checkup.physicalActivityMins ?? 0) < 30;
      final highSalt = (checkup.saltIntake ?? 0) >= 2;
      final lowDiet = (checkup.dietScore ?? 10) <= 4;
      final isFemale = (checkup.sex ?? '').toLowerCase() == 'female';

      if (result.disease == 'Diabetes' && result.level == RiskLevel.high && bmi > 25) {
        recs.addAll([
          const Recommendation(title: 'Walk 30 min daily', description: 'Start with a regular brisk walk after meals.', priority: 1),
          const Recommendation(title: 'Reduce sugar intake', description: 'Avoid sweet drinks and reduce sugary snacks.', priority: 2),
          const Recommendation(title: 'Check blood sugar weekly', description: 'Track readings consistently if a device is available.', priority: 3),
        ]);
      } else if (result.disease == 'Diabetes' && result.level == RiskLevel.high && sedentary) {
        recs.addAll([
          const Recommendation(title: 'Start with 10 min walks', description: 'Begin with short daily walks and increase gradually.', priority: 1),
          const Recommendation(title: 'Avoid rice at dinner', description: 'Shift the evening meal toward dal, vegetables, and salad.', priority: 2),
          const Recommendation(title: 'Eat more vegetables', description: 'Fill half the plate with vegetables at lunch and dinner.', priority: 3),
        ]);
      } else if (result.disease == 'Hypertension' && result.level == RiskLevel.high && highSalt) {
        recs.addAll([
          const Recommendation(title: 'Reduce salt to < 5g/day', description: 'Use less salt while cooking and avoid adding extra at the table.', priority: 1),
          const Recommendation(title: 'Avoid pickles and processed food', description: 'Packaged salty foods can sharply raise blood pressure.', priority: 2),
          const Recommendation(title: 'Monitor BP weekly', description: 'Repeat checks weekly to see if changes are helping.', priority: 3),
        ]);
      } else if (result.disease == 'Hypertension' && result.level == RiskLevel.high && bmi > 25) {
        recs.addAll([
          const Recommendation(title: 'Lose 5 kg gradually', description: 'Aim for slow and sustainable weight reduction.', priority: 1),
          const Recommendation(title: 'Walk briskly 30 min', description: 'Regular walking helps reduce blood pressure and weight.', priority: 2),
          const Recommendation(title: 'Reduce stress with breathing', description: 'Practice slow deep breathing for five minutes daily.', priority: 3),
        ]);
      } else if (result.disease == 'Anemia' && result.level == RiskLevel.high && isFemale) {
        recs.addAll([
          const Recommendation(title: 'Eat spinach, lentils, jaggery daily', description: 'Include iron-rich foods regularly in meals.', priority: 1),
          const Recommendation(title: 'Take iron supplements if prescribed', description: 'Follow advice from the health worker or doctor.', priority: 2),
          const Recommendation(title: 'Eat with lemon for better absorption', description: 'Vitamin C improves iron absorption from meals.', priority: 3),
        ]);
      } else if (result.disease == 'Anemia' && result.level == RiskLevel.high && lowDiet) {
        recs.addAll([
          const Recommendation(title: 'Add dark green vegetables', description: 'Leafy vegetables improve daily iron intake.', priority: 1),
          const Recommendation(title: 'Cook in iron vessel', description: 'Cooking in iron utensils can modestly improve iron intake.', priority: 2),
          const Recommendation(title: 'Avoid tea after meals', description: 'Tea can reduce iron absorption when taken immediately after eating.', priority: 3),
        ]);
      }

      if (recs.isEmpty) {
        recs.addAll([
          const Recommendation(title: 'Stay active daily', description: 'Try to walk and move regularly through the day.', priority: 1),
          const Recommendation(title: 'Choose balanced meals', description: 'Prefer vegetables, pulses, and fresh foods over packaged foods.', priority: 2),
          const Recommendation(title: 'Repeat checkups regularly', description: 'Monitoring helps catch changes early.', priority: 3),
        ]);
      }

      recs.add(
        const Recommendation(
          title: 'Visit a health center if symptoms worsen',
          description: 'Seek in-person care quickly if breathlessness, dizziness, or weakness gets worse.',
          priority: 4,
        ),
      );
      map[result.disease] = recs;
    }

    return map;
  }
}
