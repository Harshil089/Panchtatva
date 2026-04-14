import '../../domain/entities/checkup.dart';
import '../../domain/repositories/i_checkup_repository.dart';
import '../datasources/local_data_source.dart';

class CheckupRepository implements ICheckupRepository {
  const CheckupRepository(this.localDataSource);

  final LocalDataSource localDataSource;

  @override
  Future<List<Checkup>> getCheckups() => localDataSource.getCheckups();

  @override
  Future<void> saveCheckup(Checkup checkup) => localDataSource.saveCheckup(checkup);
}
