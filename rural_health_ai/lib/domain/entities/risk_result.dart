enum RiskLevel { low, medium, high }

class RiskResult {
  const RiskResult({
    required this.disease,
    required this.probability,
    required this.level,
    required this.topFactors,
    required this.confidence,
  });

  final String disease;
  final double probability;
  final RiskLevel level;
  final List<String> topFactors;
  final double confidence;

  Map<String, dynamic> toJson() => {
        'disease': disease,
        'probability': probability,
        'level': level.name,
        'topFactors': topFactors,
        'confidence': confidence,
      };

  factory RiskResult.fromJson(Map<String, dynamic> json) => RiskResult(
        disease: json['disease'] as String,
        probability: (json['probability'] as num).toDouble(),
        level: RiskLevel.values.byName(json['level'] as String),
        topFactors: (json['topFactors'] as List<dynamic>).cast<String>(),
        confidence: (json['confidence'] as num).toDouble(),
      );
}
