import '../domain/entities/checkup.dart';

class Imputer {
  const Imputer();

  Checkup inferMissing(Checkup c) {
    final inferred = Map<String, bool>.from(c.inferredFields);
    var next = c;

    if (c.glucose == null) {
      next = next.copyWith(glucose: inferGlucose(c));
      inferred['glucose'] = true;
    }
    if (c.hemoglobin == null) {
      next = next.copyWith(hemoglobin: inferHemoglobin(c));
      inferred['hemoglobin'] = true;
    }
    if (c.systolicBP == null) {
      next = next.copyWith(systolicBP: inferSystolicBP(c));
      inferred['systolicBP'] = true;
    }
    if (c.diastolicBP == null) {
      next = next.copyWith(diastolicBP: inferDiastolicBP(c));
      inferred['diastolicBP'] = true;
    }

    return next.copyWith(inferredFields: inferred);
  }

  double inferGlucose(Checkup c) {
    if ((c.bmi ?? 0) > 30 && (c.age ?? 0) > 45) {
      return 140;
    }
    if (c.fatigue == true && c.frequentUrination == true) {
      return 160;
    }
    final age = c.age ?? 35;
    final sex = (c.sex ?? '').toLowerCase();
    if (age >= 50) {
      return sex == 'female' ? 108 : 112;
    }
    if (age >= 30) {
      return sex == 'female' ? 101 : 104;
    }
    return sex == 'female' ? 96 : 98;
  }

  double inferHemoglobin(Checkup c) {
    if ((c.sex ?? '').toLowerCase() == 'female' && c.isPregnant == true) {
      return 10.5;
    }
    if ((c.sex ?? '').toLowerCase() == 'female' && (c.dietScore ?? 10) < 3) {
      return 10.8;
    }
    return (c.sex ?? '').toLowerCase() == 'male' ? 13.5 : 11.8;
  }

  double inferSystolicBP(Checkup c) {
    if ((c.age ?? 0) > 60) {
      return 135;
    }
    if ((c.bmi ?? 0) > 30) {
      return 130;
    }
    return 120;
  }

  double inferDiastolicBP(Checkup c) {
    if ((c.age ?? 0) > 60) {
      return 85;
    }
    if ((c.bmi ?? 0) > 30) {
      return 82;
    }
    return 80;
  }

  double valueOrMedian({
    required String feature,
    required num? value,
    required Map<String, dynamic> config,
  }) {
    final medians = Map<String, dynamic>.from(config['medians'] as Map? ?? const {});
    return (value ?? medians[feature] ?? 0).toDouble();
  }
}
