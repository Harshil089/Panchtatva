import 'dart:convert';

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
    this.isPregnant,
    this.numberOfChildren,
    this.language,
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
  final bool? isPregnant;
  final int? numberOfChildren;
  final String? language;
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
    int? age,
    String? sex,
    double? weight,
    double? height,
    double? systolicBP,
    double? diastolicBP,
    double? glucose,
    double? hemoglobin,
    int? smokingFreq,
    int? alcoholFreq,
    int? physicalActivityMins,
    int? saltIntake,
    int? dietScore,
    bool? fatigue,
    bool? dizziness,
    bool? frequentUrination,
    bool? blurredVision,
    bool? isPregnant,
    int? numberOfChildren,
    String? language,
    List<Map<String, dynamic>>? riskResults,
  }) {
    return Checkup(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      householdId: householdId ?? this.householdId,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      systolicBP: systolicBP ?? this.systolicBP,
      diastolicBP: diastolicBP ?? this.diastolicBP,
      glucose: glucose ?? this.glucose,
      hemoglobin: hemoglobin ?? this.hemoglobin,
      smokingFreq: smokingFreq ?? this.smokingFreq,
      alcoholFreq: alcoholFreq ?? this.alcoholFreq,
      physicalActivityMins: physicalActivityMins ?? this.physicalActivityMins,
      saltIntake: saltIntake ?? this.saltIntake,
      dietScore: dietScore ?? this.dietScore,
      fatigue: fatigue ?? this.fatigue,
      dizziness: dizziness ?? this.dizziness,
      frequentUrination: frequentUrination ?? this.frequentUrination,
      blurredVision: blurredVision ?? this.blurredVision,
      isPregnant: isPregnant ?? this.isPregnant,
      numberOfChildren: numberOfChildren ?? this.numberOfChildren,
      language: language ?? this.language,
      riskResults: riskResults ?? this.riskResults,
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
        'isPregnant': isPregnant,
        'numberOfChildren': numberOfChildren,
        'language': language,
        'riskResults': riskResults,
      };

  String toJsonString() => jsonEncode(toJson());

  factory Checkup.empty() => Checkup(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        householdId: 'default-household',
        language: 'en',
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
        isPregnant: json['isPregnant'] as bool?,
        numberOfChildren: json['numberOfChildren'] as int?,
        language: json['language'] as String?,
        riskResults: (json['riskResults'] as List<dynamic>? ?? const [])
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList(),
      );
}
