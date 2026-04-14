import '../entities/household_member.dart';
import '../repositories/i_household_repository.dart';

class GetHouseholdUseCase {
  const GetHouseholdUseCase(this.repository);

  final IHouseholdRepository repository;

  Future<List<HouseholdMember>> call(String householdId) {
    return repository.getHouseholdMembers(householdId);
  }
}
