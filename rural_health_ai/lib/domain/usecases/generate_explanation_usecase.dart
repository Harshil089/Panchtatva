import '../entities/recommendation.dart';
import '../entities/risk_result.dart';

class GenerateExplanationUseCase {
  List<Recommendation> call(List<RiskResult> results) {
    return results
        .map(
          (result) => Recommendation(
            title: '${result.disease} follow-up',
            description: result.topFactors.isEmpty
                ? 'Capture one more checkup to improve confidence.'
                : 'Focus on ${result.topFactors.take(2).join(' and ')} during counseling.',
            priority: result.level.index + 1,
          ),
        )
        .toList();
  }
}
