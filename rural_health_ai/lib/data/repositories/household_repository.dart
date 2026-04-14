import '../../domain/entities/household_member.dart';
import '../../domain/repositories/i_household_repository.dart';
import '../datasources/local_data_source.dart';

class HouseholdRepository implements IHouseholdRepository {
  const HouseholdRepository(this.localDataSource);

  final LocalDataSource localDataSource;

  @override
  Future<List<HouseholdMember>> getHouseholdMembers(String householdId) async {
    final households = await localDataSource.getHouseholds();
    return households
        .map(
          (entity) => HouseholdMember(
            id: entity.id,
            name: entity.name,
            relation: entity.village,
          ),
        )
        .toList();
  }
}
