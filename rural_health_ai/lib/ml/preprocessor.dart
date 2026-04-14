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

  List<double> buildDiabetesFeatureVector(Checkup c, Map params) {
    final config = Map<String, dynamic>.from(params['diabetes'] as Map? ?? const {});
    final sexClass = (c.sex ?? '').toLowerCase() == 'female' ? '1' : '0';
    final classMedians = Map<String, dynamic>.from(
      (config['class_conditional_medians'] as Map? ?? const {})[sexClass] as Map? ?? const {},
    );

    final raw = <String, double>{
      'Pregnancies': (c.numberOfChildren ?? 0).toDouble(),
      'Glucose': _fallback(c.glucose, classMedians['Glucose'], config, 'Glucose'),
      'BloodPressure': _fallback(c.diastolicBP, classMedians['BloodPressure'], config, 'BloodPressure'),
      'SkinThickness': _fallback(null, classMedians['SkinThickness'], config, 'SkinThickness'),
      'Insulin': _fallback(null, classMedians['Insulin'], config, 'Insulin'),
      'BMI': _fallback(c.bmi, classMedians['BMI'], config, 'BMI'),
      'DiabetesPedigreeFunction': _fallback(null, 0.4, config, 'DiabetesPedigreeFunction'),
      'Age': (c.age ?? _imputer.valueOrMedian(feature: 'Age', value: null, config: config)).toDouble(),
    };

    return _normalize(raw, config);
  }

  List<double> buildHypertensionFeatureVector(Checkup c, Map params) {
    final config = Map<String, dynamic>.from(params['hypertension'] as Map? ?? const {});
    final raw = <String, double>{
      'Age': _imputer.valueOrMedian(feature: 'Age', value: c.age, config: config),
      'Sex': _encodeSex(c.sex),
      'BMI': _imputer.valueOrMedian(feature: 'BMI', value: c.bmi, config: config),
      'SystolicBP': _imputer.valueOrMedian(feature: 'SystolicBP', value: c.systolicBP, config: config),
      'DiastolicBP': _imputer.valueOrMedian(feature: 'DiastolicBP', value: c.diastolicBP, config: config),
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
    final config = Map<String, dynamic>.from(params['anemia'] as Map? ?? const {});
    final raw = <String, double>{
      'Age': _imputer.valueOrMedian(feature: 'Age', value: c.age, config: config),
      'Sex': _encodeSex(c.sex),
      'Hemoglobin': _imputer.valueOrMedian(feature: 'Hemoglobin', value: c.hemoglobin, config: config),
      'PregnancyStatus': c.isPregnant == true ? 1 : 0,
      'DietScore': _imputer.valueOrMedian(feature: 'DietScore', value: c.dietScore, config: config),
      'BMI': _imputer.valueOrMedian(feature: 'BMI', value: c.bmi, config: config),
      'FatigueSymptom': c.fatigue == true ? 1 : 0,
      'DizzinessSymptom': c.dizziness == true ? 1 : 0,
    };
    return _normalize(raw, config);
  }

  double _fallback(num? value, dynamic backup, Map<String, dynamic> config, String feature) {
    return (value ?? backup ?? _imputer.valueOrMedian(feature: feature, value: null, config: config)).toDouble();
  }

  List<double> _normalize(Map<String, double> raw, Map<String, dynamic> config) {
    final featureOrder = List<String>.from(config['feature_order'] as List? ?? raw.keys.toList());
    final minMap = Map<String, dynamic>.from(config['min'] as Map? ?? const {});
    final maxMap = Map<String, dynamic>.from(config['max'] as Map? ?? const {});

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
