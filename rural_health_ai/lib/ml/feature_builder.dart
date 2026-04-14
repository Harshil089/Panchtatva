import '../domain/entities/risk_result.dart';

class FeatureBuilder {
  const FeatureBuilder._();

  static RiskResult toRiskResult(
    String disease,
    List<double> output, {
    List<String>? topFactors,
    int positiveClassIndex = 1,
  }) {
    final safeIndex = output.isEmpty ? 0 : positiveClassIndex.clamp(0, output.length - 1);
    final probability = output.isEmpty ? 0.0 : output[safeIndex].clamp(0.0, 1.0);
    return RiskResult(
      disease: disease,
      probability: probability,
      level: probability >= 0.7
          ? RiskLevel.high
          : probability >= 0.4
              ? RiskLevel.medium
              : RiskLevel.low,
      topFactors: topFactors ??
          switch (disease) {
            'Diabetes' => ['Glucose', 'BMI', 'Age'],
            'Hypertension' => ['SystolicBP', 'DiastolicBP', 'BMI'],
            _ => ['Hemoglobin', 'DietScore', 'Fatigue'],
          },
      confidence: probability >= 0.5 ? 0.86 : 0.74,
    );
  }
}
