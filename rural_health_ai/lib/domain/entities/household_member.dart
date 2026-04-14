class HouseholdMember {
  const HouseholdMember({
    required this.id,
    required this.name,
    required this.relation,
    this.age,
    this.sex,
  });

  final String id;
  final String name;
  final String relation;
  final int? age;
  final String? sex;
}
