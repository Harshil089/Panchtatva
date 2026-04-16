import '../domain/entities/checkup.dart';
import 'onnx_runner.dart';
import 'preprocessor.dart';

class FeatureImportance {
  const FeatureImportance({
    required this.name,
    required this.score,
    required this.isRiskIncreasing,
    required this.value,
  });

  final String name;
  final double score;
  final bool isRiskIncreasing;
  final double value;
}

class XaiEngine {
  XaiEngine({
    required this.runner,
    required this.preprocessor,
  });

  final OnnxRunner runner;
  final Preprocessor preprocessor;

  Future<List<FeatureImportance>> computeFeatureImportance({
    required String disease,
    required List<double> featureVector,
    required List<double> baselineVector,
    required List<String> featureNames,
    required Checkup checkup,
  }) async {
    final modelName = disease.toLowerCase();
    final original = await runner.runInference(modelName, featureVector);
    final originalProbability = original.length > 1 ? original[1] : original.firstOrNull ?? 0;
    final scores = <FeatureImportance>[];

    for (var i = 0; i < featureVector.length && i < featureNames.length; i++) {
      final permuted = List<double>.from(featureVector);
      permuted[i] = i < baselineVector.length ? baselineVector[i] : 0;
      final permutedOutput = await runner.runInference(modelName, permuted);
      final permutedProbability = permutedOutput.length > 1 ? permutedOutput[1] : permutedOutput.firstOrNull ?? 0;
      final score = (originalProbability - permutedProbability).abs();
      scores.add(
        FeatureImportance(
          name: featureNames[i],
          score: score,
          isRiskIncreasing: isRiskIncreasing(featureNames[i], featureVector[i], disease),
          value: featureVector[i],
        ),
      );
    }

    scores.sort((a, b) => b.score.compareTo(a.score));
    return scores.take(5).toList();
  }

  String humanizeFeatureName(String technicalName, String language) {
    const labels = {
      'en': {
        'Glucose': 'Blood Sugar',
        'BMI': 'Body Weight Index (BMI)',
        'Age': 'Age',
        'BloodPressure': 'Blood Pressure',
        'SystolicBP': 'Upper Blood Pressure',
        'DiastolicBP': 'Lower Blood Pressure',
        'Hemoglobin': 'Hemoglobin',
        'DietScore': 'Diet Quality',
        'FatigueSymptom': 'Tiredness',
        'DizzinessSymptom': 'Dizziness',
        'SaltIntake': 'Salt Intake',
        'PhysicalActivity': 'Physical Activity',
      },
      'hi': {
        'Glucose': 'ब्लड शुगर',
        'BMI': 'बीएमआई',
        'Age': 'उम्र',
        'BloodPressure': 'रक्तचाप',
        'SystolicBP': 'ऊपरी रक्तचाप',
        'DiastolicBP': 'निचला रक्तचाप',
        'Hemoglobin': 'हीमोग्लोबिन',
        'DietScore': 'खान-पान की गुणवत्ता',
        'FatigueSymptom': 'थकान',
        'DizzinessSymptom': 'चक्कर',
        'SaltIntake': 'नमक सेवन',
        'PhysicalActivity': 'शारीरिक गतिविधि',
      },
      'mr': {
        'Glucose': 'रक्तातील साखर',
        'BMI': 'बीएमआय',
        'Age': 'वय',
        'BloodPressure': 'रक्तदाब',
        'SystolicBP': 'वरचा रक्तदाब',
        'DiastolicBP': 'खालचा रक्तदाब',
        'Hemoglobin': 'हिमोग्लोबिन',
        'DietScore': 'आहाराची गुणवत्ता',
        'FatigueSymptom': 'थकवा',
        'DizzinessSymptom': 'गरगरणे',
        'SaltIntake': 'मीठ सेवन',
        'PhysicalActivity': 'शारीरिक हालचाल',
      },
    };
    return labels[language]?[technicalName] ?? labels['en']?[technicalName] ?? technicalName;
  }

  bool isRiskIncreasing(String featureName, double featureValue, String disease) {
    final normalizedDisease = disease.toLowerCase();
    return switch ('$normalizedDisease::$featureName') {
      'diabetes::Glucose' => featureValue > 0.55,
      'diabetes::BMI' => featureValue > 0.55,
      'diabetes::Age' => featureValue > 0.50,
      'hypertension::SystolicBP' => featureValue > 0.5,
      'hypertension::DiastolicBP' => featureValue > 0.5,
      'hypertension::SaltIntake' => featureValue > 0.5,
      'anemia::Hemoglobin' => featureValue < 0.45,
      'anemia::DietScore' => featureValue < 0.45,
      'anemia::FatigueSymptom' => featureValue > 0.5,
      _ => featureValue > 0.5,
    };
  }
}

extension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
