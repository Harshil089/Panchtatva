class Imputer {
  const Imputer();

  double valueOrMedian({
    required String feature,
    required num? value,
    required Map<String, dynamic> config,
  }) {
    final medians = Map<String, dynamic>.from(config['medians'] as Map? ?? const {});
    return (value ?? medians[feature] ?? 0).toDouble();
  }
}
