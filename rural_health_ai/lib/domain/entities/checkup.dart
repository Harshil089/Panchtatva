import 'dart:convert';

const Object _unset = Object();

class Checkup {
  const Checkup({
    required this.id,
    required this.timestamp,
    required this.householdId,
    this.age,
    this.sex,
    this.weight,
    this.height,
    this.systolicBP,
    this.diastolicBP,
    this.glucose,
    this.hemoglobin,
    this.smokingFreq,
    this.alcoholFreq,
    this.physicalActivityMins,
    this.saltIntake,
    this.dietScore,
    this.fatigue,
    this.dizziness,
    this.frequentUrination,
    this.blurredVision,
    this.headaches,
    this.shortnessOfBreath,
    this.paleSkin,
    this.swollenFeet,
    this.isPregnant,
    this.numberOfChildren,
    this.language,
    this.memberId,
    this.memberName,
    this.campaignId,
    this.simulationPlan,
    this.inferredFields = const {},
    this.riskResults = const [],
  });

  final String id;
  final DateTime timestamp;
  final String householdId;
  final int? age;
  final String? sex;
  final double? weight;
  final double? height;
  final double? systolicBP;
  final double? diastolicBP;
  final double? glucose;
  final double? hemoglobin;
  final int? smokingFreq;
  final int? alcoholFreq;
  final int? physicalActivityMins;
  final int? saltIntake;
  final int? dietScore;
  final bool? fatigue;
  final bool? dizziness;
  final bool? frequentUrination;
  final bool? blurredVision;
  final bool? headaches;
  final bool? shortnessOfBreath;
  final bool? paleSkin;
  final bool? swollenFeet;
  final bool? isPregnant;
  final int? numberOfChildren;
  final String? language;
  final String? memberId;
  final String? memberName;
  final String? campaignId;
  final String? simulationPlan;
  final Map<String, bool> inferredFields;
  final List<Map<String, dynamic>> riskResults;

  double? get bmi {
    if (weight == null || height == null || height == 0) {
      return null;
    }
    final meters = height! / 100;
    return weight! / (meters * meters);
  }

  Checkup copyWith({
    String? id,
    DateTime? timestamp,
    String? householdId,
    Object? age = _unset,
    Object? sex = _unset,
    Object? weight = _unset,
    Object? height = _unset,
    Object? systolicBP = _unset,
    Object? diastolicBP = _unset,
    Object? glucose = _unset,
    Object? hemoglobin = _unset,
    Object? smokingFreq = _unset,
    Object? alcoholFreq = _unset,
    Object? physicalActivityMins = _unset,
    Object? saltIntake = _unset,
    Object? dietScore = _unset,
    Object? fatigue = _unset,
    Object? dizziness = _unset,
    Object? frequentUrination = _unset,
    Object? blurredVision = _unset,
    Object? headaches = _unset,
    Object? shortnessOfBreath = _unset,
    Object? paleSkin = _unset,
    Object? swollenFeet = _unset,
    Object? isPregnant = _unset,
    Object? numberOfChildren = _unset,
    Object? language = _unset,
    Object? memberId = _unset,
    Object? memberName = _unset,
    Object? campaignId = _unset,
    Object? simulationPlan = _unset,
    Object? inferredFields = _unset,
    Object? riskResults = _unset,
  }) {
    return Checkup(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      householdId: householdId ?? this.householdId,
      age: identical(age, _unset) ? this.age : age as int?,
      sex: identical(sex, _unset) ? this.sex : sex as String?,
      weight: identical(weight, _unset) ? this.weight : weight as double?,
      height: identical(height, _unset) ? this.height : height as double?,
      systolicBP: identical(systolicBP, _unset) ? this.systolicBP : systolicBP as double?,
      diastolicBP: identical(diastolicBP, _unset) ? this.diastolicBP : diastolicBP as double?,
      glucose: identical(glucose, _unset) ? this.glucose : glucose as double?,
      hemoglobin: identical(hemoglobin, _unset) ? this.hemoglobin : hemoglobin as double?,
      smokingFreq: identical(smokingFreq, _unset) ? this.smokingFreq : smokingFreq as int?,
      alcoholFreq: identical(alcoholFreq, _unset) ? this.alcoholFreq : alcoholFreq as int?,
      physicalActivityMins: identical(physicalActivityMins, _unset) ? this.physicalActivityMins : physicalActivityMins as int?,
      saltIntake: identical(saltIntake, _unset) ? this.saltIntake : saltIntake as int?,
      dietScore: identical(dietScore, _unset) ? this.dietScore : dietScore as int?,
      fatigue: identical(fatigue, _unset) ? this.fatigue : fatigue as bool?,
      dizziness: identical(dizziness, _unset) ? this.dizziness : dizziness as bool?,
      frequentUrination: identical(frequentUrination, _unset) ? this.frequentUrination : frequentUrination as bool?,
      blurredVision: identical(blurredVision, _unset) ? this.blurredVision : blurredVision as bool?,
      headaches: identical(headaches, _unset) ? this.headaches : headaches as bool?,
      shortnessOfBreath: identical(shortnessOfBreath, _unset) ? this.shortnessOfBreath : shortnessOfBreath as bool?,
      paleSkin: identical(paleSkin, _unset) ? this.paleSkin : paleSkin as bool?,
      swollenFeet: identical(swollenFeet, _unset) ? this.swollenFeet : swollenFeet as bool?,
      isPregnant: identical(isPregnant, _unset) ? this.isPregnant : isPregnant as bool?,
      numberOfChildren: identical(numberOfChildren, _unset) ? this.numberOfChildren : numberOfChildren as int?,
      language: identical(language, _unset) ? this.language : language as String?,
      memberId: identical(memberId, _unset) ? this.memberId : memberId as String?,
      memberName: identical(memberName, _unset) ? this.memberName : memberName as String?,
      campaignId: identical(campaignId, _unset) ? this.campaignId : campaignId as String?,
      simulationPlan: identical(simulationPlan, _unset) ? this.simulationPlan : simulationPlan as String?,
      inferredFields: identical(inferredFields, _unset) ? this.inferredFields : inferredFields as Map<String, bool>,
      riskResults: identical(riskResults, _unset) ? this.riskResults : riskResults as List<Map<String, dynamic>>,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'householdId': householdId,
        'age': age,
        'sex': sex,
        'weight': weight,
        'height': height,
        'systolicBP': systolicBP,
        'diastolicBP': diastolicBP,
        'glucose': glucose,
        'hemoglobin': hemoglobin,
        'smokingFreq': smokingFreq,
        'alcoholFreq': alcoholFreq,
        'physicalActivityMins': physicalActivityMins,
        'saltIntake': saltIntake,
        'dietScore': dietScore,
        'fatigue': fatigue,
        'dizziness': dizziness,
        'frequentUrination': frequentUrination,
        'blurredVision': blurredVision,
        'headaches': headaches,
        'shortnessOfBreath': shortnessOfBreath,
        'paleSkin': paleSkin,
        'swollenFeet': swollenFeet,
        'isPregnant': isPregnant,
        'numberOfChildren': numberOfChildren,
        'language': language,
        'memberId': memberId,
        'memberName': memberName,
        'campaignId': campaignId,
        'simulationPlan': simulationPlan,
        'inferredFields': inferredFields,
        'riskResults': riskResults,
      };

  String toJsonString() => jsonEncode(toJson());

  factory Checkup.empty() => Checkup(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        householdId: 'default-household',
        language: 'en',
        inferredFields: const {},
      );

  factory Checkup.fromJson(Map<String, dynamic> json) => Checkup(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        householdId: json['householdId'] as String,
        age: json['age'] as int?,
        sex: json['sex'] as String?,
        weight: (json['weight'] as num?)?.toDouble(),
        height: (json['height'] as num?)?.toDouble(),
        systolicBP: (json['systolicBP'] as num?)?.toDouble(),
        diastolicBP: (json['diastolicBP'] as num?)?.toDouble(),
        glucose: (json['glucose'] as num?)?.toDouble(),
        hemoglobin: (json['hemoglobin'] as num?)?.toDouble(),
        smokingFreq: json['smokingFreq'] as int?,
        alcoholFreq: json['alcoholFreq'] as int?,
        physicalActivityMins: json['physicalActivityMins'] as int?,
        saltIntake: json['saltIntake'] as int?,
        dietScore: json['dietScore'] as int?,
        fatigue: json['fatigue'] as bool?,
        dizziness: json['dizziness'] as bool?,
        frequentUrination: json['frequentUrination'] as bool?,
        blurredVision: json['blurredVision'] as bool?,
        headaches: json['headaches'] as bool?,
        shortnessOfBreath: json['shortnessOfBreath'] as bool?,
        paleSkin: json['paleSkin'] as bool?,
        swollenFeet: json['swollenFeet'] as bool?,
        isPregnant: json['isPregnant'] as bool?,
        numberOfChildren: json['numberOfChildren'] as int?,
        language: json['language'] as String?,
        memberId: json['memberId'] as String?,
        memberName: json['memberName'] as String?,
        campaignId: json['campaignId'] as String?,
        simulationPlan: json['simulationPlan'] as String?,
        inferredFields: (json['inferredFields'] as Map?)?.map(
              (key, value) => MapEntry(key.toString(), value == true),
            ) ??
            const {},
        riskResults: (json['riskResults'] as List<dynamic>? ?? const [])
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList(),
      );
}
