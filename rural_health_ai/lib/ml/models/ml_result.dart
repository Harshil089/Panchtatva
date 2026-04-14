class MlResult {
  const MlResult({
    required this.model,
    required this.probabilities,
  });

  final String model;
  final List<double> probabilities;
}
