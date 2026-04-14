class Failure implements Exception {
  const Failure(this.message);

  final String message;

  @override
  String toString() => 'Failure($message)';
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

class ModelFailure extends Failure {
  const ModelFailure(super.message);
}
