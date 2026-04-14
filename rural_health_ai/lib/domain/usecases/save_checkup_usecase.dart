import '../entities/checkup.dart';
import '../repositories/i_checkup_repository.dart';

class SaveCheckupUseCase {
  const SaveCheckupUseCase(this.repository);

  final ICheckupRepository repository;

  Future<void> call(Checkup checkup) => repository.saveCheckup(checkup);
}
