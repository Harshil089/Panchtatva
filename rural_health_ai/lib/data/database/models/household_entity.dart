class HouseholdEntity {
  const HouseholdEntity({
    required this.id,
    required this.name,
    required this.village,
  });

  final String id;
  final String name;
  final String village;

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'village': village};

  factory HouseholdEntity.fromMap(Map<String, dynamic> map) => HouseholdEntity(
        id: map['id'] as String,
        name: map['name'] as String,
        village: map['village'] as String,
      );
}
