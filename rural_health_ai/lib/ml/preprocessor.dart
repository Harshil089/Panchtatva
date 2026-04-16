import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/entities/checkup.dart';
import 'imputer.dart';

class Preprocessor {
  Preprocessor({Imputer? imputer}) : _imputer = imputer ?? const Imputer();

  final Imputer _imputer;

  Map<String, dynamic> loadParams(String jsonString) {
    return jsonDecode(jsonString) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> loadBundledParams() async {
    final raw = await rootBundle.loadString('assets/preprocessing_params.json');
    return loadParams(raw);
  }

  Future<Map<String, dynamic>> loadBundledManifest() async {
    final raw = await rootBundle.loadString('assets/model_manifest.json');
    return loadParams(raw);
  }

  List<String> featureOrderFor(Map params, String modelName) {
    final config = _modelConfig(params, modelName);
    return List<String>.from(config['feature_order'] as List? ?? const []);
  }

  List<double> baselineVectorFor(Map params, String modelName) {
    final config = _modelConfig(params, modelName);
    final medians = _imputationMedians(config);
    final featureOrder = featureOrderFor(params, modelName);
    final raw = <String, double>{
      for (final feature in featureOrder) feature: (medians[feature] as num?)?.toDouble() ?? 0,
    };
    return _normalize(raw, config);
  }

  List<double> buildDiabetesFeatureVector(Checkup c, Map params) {
    final config = _modelConfig(params, 'diabetes');
    final medians = _imputationMedians(config);

    final raw = <String, double>{
      'Pregnancies': _fallback(c.numberOfChildren, medians['Pregnancies'], config, 'Pregnancies'),
      'Glucose': _sanitizeZeroAsMissing(c.glucose ?? _imputer.inferGlucose(c), config, 'Glucose'),
      'BloodPressure': _sanitizeZeroAsMissing(c.diastolicBP, config, 'BloodPressure'),
      'SkinThickness': _fallback(null, medians['SkinThickness'], config, 'SkinThickness'),
      'Insulin': _fallback(null, medians['Insulin'], config, 'Insulin'),
      'BMI': _sanitizeZeroAsMissing(c.bmi, config, 'BMI'),
      'DiabetesPedigreeFunction': _fallback(null, medians['DiabetesPedigreeFunction'], config, 'DiabetesPedigreeFunction'),
      'Age': _fallback(c.age, medians['Age'], config, 'Age'),
    };

    return _normalize(raw, config);
  }

  List<double> buildHypertensionFeatureVector(Checkup c, Map params) {
    final config = _modelConfig(params, 'hypertension');
    final raw = <String, double>{
      'Age': _imputer.valueOrMedian(feature: 'Age', value: c.age, config: config),
      'Sex': _encodeSex(c.sex),
      'BMI': _imputer.valueOrMedian(feature: 'BMI', value: c.bmi, config: config),
      'SystolicBP': _imputer.valueOrMedian(
        feature: 'SystolicBP',
        value: c.systolicBP ?? _imputer.inferSystolicBP(c),
        config: config,
      ),
      'DiastolicBP': _imputer.valueOrMedian(
        feature: 'DiastolicBP',
        value: c.diastolicBP ?? _imputer.inferDiastolicBP(c),
        config: config,
      ),
      'SmokingFreq': _imputer.valueOrMedian(feature: 'SmokingFreq', value: c.smokingFreq, config: config),
      'AlcoholFreq': _imputer.valueOrMedian(feature: 'AlcoholFreq', value: c.alcoholFreq, config: config),
      'SaltIntake': _imputer.valueOrMedian(feature: 'SaltIntake', value: c.saltIntake, config: config),
      'PhysicalActivity': _imputer.valueOrMedian(
        feature: 'PhysicalActivity',
        value: c.physicalActivityMins,
        config: config,
      ),
      'FamilyHistory': 0,
    };
    return _normalize(raw, config);
  }

  List<double> buildAnemiaFeatureVector(Checkup c, Map params) {
    final config = _modelConfig(params, 'anemia');
    final raw = <String, double>{
      'Age': _imputer.valueOrMedian(feature: 'Age', value: c.age, config: config),
      'Sex': _encodeSex(c.sex),
      'Hemoglobin': _imputer.valueOrMedian(
        feature: 'Hemoglobin',
        value: c.hemoglobin ?? _imputer.inferHemoglobin(c),
        config: config,
      ),
      'PregnancyStatus': c.isPregnant == true ? 1 : 0,
      'DietScore': _imputer.valueOrMedian(feature: 'DietScore', value: c.dietScore, config: config),
      'BMI': _imputer.valueOrMedian(feature: 'BMI', value: c.bmi, config: config),
      'FatigueSymptom': c.fatigue == true ? 1 : 0,
      'DizzinessSymptom': c.dizziness == true ? 1 : 0,
    };
    return _normalize(raw, config);
  }

  Map<String, dynamic> _modelConfig(Map params, String modelName) {
    final models = Map<String, dynamic>.from(params['models'] as Map? ?? const {});
    final nested = models[modelName];
    if (nested is Map) {
      return Map<String, dynamic>.from(nested);
    }
    return Map<String, dynamic>.from(params[modelName] as Map? ?? const {});
  }

  Map<String, dynamic> _imputationMedians(Map<String, dynamic> config) {
    final imputation = Map<String, dynamic>.from(config['imputation'] as Map? ?? const {});
    return Map<String, dynamic>.from(imputation['medians'] as Map? ?? config['medians'] as Map? ?? const {});
  }

  List<String> _zeroAsMissing(Map<String, dynamic> config) {
    final imputation = Map<String, dynamic>.from(config['imputation'] as Map? ?? const {});
    return List<String>.from(imputation['zero_as_missing'] as List? ?? const []);
  }

  double _fallback(num? value, dynamic backup, Map<String, dynamic> config, String feature) {
    return (value ?? backup ?? _imputer.valueOrMedian(feature: feature, value: null, config: config)).toDouble();
  }

  double _sanitizeZeroAsMissing(num? value, Map<String, dynamic> config, String feature) {
    final normalizedValue = value == 0 && _zeroAsMissing(config).contains(feature) ? null : value;
    final medians = _imputationMedians(config);
    return _fallback(normalizedValue, medians[feature], config, feature);
  }

  List<double> _normalize(Map<String, double> raw, Map<String, dynamic> config) {
    final featureOrder = List<String>.from(config['feature_order'] as List? ?? raw.keys.toList());
    final normalization = Map<String, dynamic>.from(config['normalization'] as Map? ?? const {});
    final minMap = Map<String, dynamic>.from(normalization['min'] as Map? ?? config['min'] as Map? ?? const {});
    final maxMap = Map<String, dynamic>.from(normalization['max'] as Map? ?? config['max'] as Map? ?? const {});

    return featureOrder.map((feature) {
      final value = raw[feature] ?? 0;
      final min = (minMap[feature] ?? 0).toDouble();
      final max = (maxMap[feature] ?? 1).toDouble();
      if (max <= min) {
        return value;
      }
      return ((value - min) / (max - min)).clamp(0.0, 1.0);
    }).toList();
  }

  double _encodeSex(String? sex) {
    final normalized = (sex ?? '').toLowerCase();
    if (normalized == 'female') {
      return 1;
    }
    if (normalized == 'male') {
      return 0;
    }
    return 0.5;
  }
}
