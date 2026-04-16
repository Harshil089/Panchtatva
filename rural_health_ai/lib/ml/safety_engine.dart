import '../domain/entities/checkup.dart';
import '../domain/entities/risk_result.dart';

enum ConfidenceLevel { high, medium, estimate }

class SafetyAssessment {
  const SafetyAssessment({
    required this.criticalAlerts,
    required this.warnings,
    required this.overallConfidence,
  });

  final List<String> criticalAlerts;
  final List<String> warnings;
  final ConfidenceLevel overallConfidence;
}

class SafetyEngine {
  const SafetyEngine();

  SafetyAssessment assess(Checkup c, List<RiskResult> results) {
    final critical = <String>[];
    final warnings = <String>[];

    if ((c.systolicBP ?? 0) > 180 || (c.diastolicBP ?? 0) > 120) {
      critical.add('Hypertensive crisis — seek emergency care immediately');
    }
    if ((c.glucose ?? 0) > 400) {
      critical.add('Dangerously high blood sugar — seek emergency care');
    }
    if ((c.hemoglobin ?? 99) < 7) {
      critical.add('Severely low blood — urgent medical attention needed');
    }

    final highRisks = results.where((item) => item.level == RiskLevel.high).toList();
    if (highRisks.length >= 2) {
      warnings.add('Multiple diseases are at high risk at the same time');
    }
    if (results.any((item) => item.probability > 0.9)) {
      warnings.add('One or more risks are extremely high');
    }
    if ((c.age ?? 0) > 70 && highRisks.isNotEmpty) {
      warnings.add('Older age plus high risk needs close follow-up');
    }

    final missingCount = [
      c.systolicBP,
      c.diastolicBP,
      c.glucose,
      c.hemoglobin,
      c.weight,
      c.height,
    ].where((item) => item == null).length;
    final unusual = (c.glucose ?? 100) < 60 && (c.bmi ?? 20) > 35;

    final confidence = missingCount > 3 || unusual
        ? ConfidenceLevel.estimate
        : missingCount > 1
            ? ConfidenceLevel.medium
            : ConfidenceLevel.high;

    if (confidence == ConfidenceLevel.estimate) {
      warnings.add('Estimate only — enter blood pressure and glucose for accurate results');
    }

    return SafetyAssessment(
      criticalAlerts: critical,
      warnings: warnings,
      overallConfidence: confidence,
    );
  }
}
