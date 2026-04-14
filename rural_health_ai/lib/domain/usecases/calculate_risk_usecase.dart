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
    final manifest = await preprocessor.loadBundledManifest();
    final diabetesFeatures = preprocessor.buildDiabetesFeatureVector(checkup, params);
    final htnFeatures = preprocessor.buildHypertensionFeatureVector(checkup, params);
    final anemiaFeatures = preprocessor.buildAnemiaFeatureVector(checkup, params);

    final diabetes = await runner.runInference('diabetes', diabetesFeatures);
    final hypertension = await runner.runInference('hypertension', htnFeatures);
    final anemia = await runner.runInference('anemia', anemiaFeatures);

    return [
      FeatureBuilder.toRiskResult(
        'Diabetes',
        diabetes,
        topFactors: _topFactorsFor(manifest, 'diabetes'),
        positiveClassIndex: _positiveClassIndexFor(manifest, 'diabetes'),
      ),
      FeatureBuilder.toRiskResult(
        'Hypertension',
        hypertension,
        topFactors: _topFactorsFor(manifest, 'hypertension'),
        positiveClassIndex: _positiveClassIndexFor(manifest, 'hypertension'),
      ),
      FeatureBuilder.toRiskResult(
        'Anemia',
        anemia,
        topFactors: _topFactorsFor(manifest, 'anemia'),
        positiveClassIndex: _positiveClassIndexFor(manifest, 'anemia'),
      ),
    ];
  }

  List<String>? _topFactorsFor(Map<String, dynamic> manifest, String modelName) {
    final models = Map<String, dynamic>.from(manifest['models'] as Map? ?? const {});
    final config = Map<String, dynamic>.from(models[modelName] as Map? ?? const {});
    final factors = config['top_factors'] as List?;
    return factors?.cast<String>();
  }

  int _positiveClassIndexFor(Map<String, dynamic> manifest, String modelName) {
    final models = Map<String, dynamic>.from(manifest['models'] as Map? ?? const {});
    final config = Map<String, dynamic>.from(models[modelName] as Map? ?? const {});
    return (config['positive_class_index'] as num?)?.toInt() ?? 1;
  }
}
