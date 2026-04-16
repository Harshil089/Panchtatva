import '../domain/entities/risk_result.dart';

class ExplanationTemplates {
  const ExplanationTemplates._();

  static const Map<String, Map<String, String>> _fragments = {
    'Diabetes': {
      'Glucose': 'Your blood sugar reading is elevated',
      'BMI': 'your BMI suggests extra body weight',
      'Age': 'age can increase long-term diabetes risk',
      'Pregnancies': 'pregnancy history can increase diabetes vulnerability',
    },
    'Hypertension': {
      'SystolicBP': 'your upper blood pressure reading is high',
      'DiastolicBP': 'your lower blood pressure reading is above the healthy range',
      'BMI': 'extra body weight can push blood pressure upward',
      'SaltIntake': 'higher salt intake can increase blood pressure',
    },
    'Anemia': {
      'Hemoglobin': 'your hemoglobin value is lower than expected',
      'DietScore': 'diet quality may not be supporting enough iron intake',
      'FatigueSymptom': 'feeling tired is commonly linked with anemia',
      'DizzinessSymptom': 'dizziness can happen when hemoglobin is low',
    },
  };

  static String build(String disease, RiskResult result) {
    final factors = result.topFactors.take(2).toList();
    final diseaseMap = _fragments[disease] ?? const {};
    final pieces = factors.map((factor) => diseaseMap[factor] ?? factor.toLowerCase()).toList();

    if (pieces.isEmpty) {
      return 'This result is based on the health details captured during your checkup.';
    }
    if (pieces.length == 1) {
      return '${_capitalize(pieces.first)}. This is an important factor for $disease risk.';
    }

    return '${_capitalize(pieces[0])} and ${pieces[1]}. These are two of the strongest factors affecting your $disease risk.';
  }

  static String _capitalize(String value) {
    if (value.isEmpty) {
      return value;
    }
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }
}
