import '../entities/household_member.dart';

abstract class IHouseholdRepository {
  Future<List<HouseholdMember>> getHouseholdMembers(String householdId);
}
