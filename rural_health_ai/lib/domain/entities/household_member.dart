class HouseholdMember {
  const HouseholdMember({
    required this.id,
    required this.householdId,
    required this.name,
    this.village,
    this.age,
    this.sex,
    this.lastCheckupDate,
    this.riskResults = const [],
  });

  final String id;
  final String householdId;
  final String name;
  final String? village;
  final int? age;
  final String? sex;
  final DateTime? lastCheckupDate;
  final List<Map<String, dynamic>> riskResults;

  Map<String, dynamic> toJson() => {
        'id': id,
        'householdId': householdId,
        'name': name,
        'village': village,
        'age': age,
        'sex': sex,
        'lastCheckupDate': lastCheckupDate?.toIso8601String(),
        'riskResults': riskResults,
      };

  factory HouseholdMember.fromJson(Map<String, dynamic> json) => HouseholdMember(
        id: json['id'] as String,
        householdId: json['householdId'] as String,
        name: json['name'] as String,
        village: json['village'] as String?,
        age: json['age'] as int?,
        sex: json['sex'] as String?,
        lastCheckupDate: json['lastCheckupDate'] != null ? DateTime.parse(json['lastCheckupDate'] as String) : null,
        riskResults: (json['riskResults'] as List<dynamic>? ?? const [])
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList(),
      );
}
