import '../database/dao/checkup_dao.dart';
import '../database/dao/household_dao.dart';
import '../database/models/household_entity.dart';
import '../../domain/entities/checkup.dart';

class LocalDataSource {
  LocalDataSource({
    required this.checkupDao,
    required this.householdDao,
  });

  final CheckupDao checkupDao;
  final HouseholdDao householdDao;

  Future<void> saveCheckup(Checkup checkup) => checkupDao.insert(checkup);
  Future<List<Checkup>> getCheckups() => checkupDao.getAll();
  Future<List<HouseholdEntity>> getHouseholds() => householdDao.getAll();
}
