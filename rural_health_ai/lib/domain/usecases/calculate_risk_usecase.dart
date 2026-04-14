import '../../domain/entities/checkup.dart';
import '../../domain/entities/risk_result.dart';
import '../../ml/feature_builder.dart';
import '../../ml/onnx_runner.dart';
import '../../ml/preprocessor.dart';

class CalculateRiskUseCase {
  CalculateRiskUseCase({
    required this.runner,
    required this.preprocessor,
  });

  final OnnxRunner runner;
  final Preprocessor preprocessor;

  Future<List<RiskResult>> call(Checkup checkup) async {
    await runner.loadModels();
    final params = await preprocessor.loadBundledParams();
    final diabetesFeatures = preprocessor.buildDiabetesFeatureVector(checkup, params);
    final htnFeatures = preprocessor.buildHypertensionFeatureVector(checkup, params);
    final anemiaFeatures = preprocessor.buildAnemiaFeatureVector(checkup, params);

    final diabetes = await runner.runInference('diabetes', diabetesFeatures);
    final hypertension = await runner.runInference('hypertension', htnFeatures);
    final anemia = await runner.runInference('anemia', anemiaFeatures);

    return [
      FeatureBuilder.toRiskResult('Diabetes', diabetes),
      FeatureBuilder.toRiskResult('Hypertension', hypertension),
      FeatureBuilder.toRiskResult('Anemia', anemia),
    ];
  }
}
