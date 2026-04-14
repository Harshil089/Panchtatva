import '../entities/checkup.dart';

abstract class ICheckupRepository {
  Future<void> saveCheckup(Checkup checkup);
  Future<List<Checkup>> getCheckups();
}
