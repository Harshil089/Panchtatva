import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/checkup.dart';
import '../../domain/entities/risk_result.dart';
import '../../domain/usecases/calculate_risk_usecase.dart';
import '../../ml/onnx_runner.dart';
import '../../ml/preprocessor.dart';

final preprocessorProvider = Provider<Preprocessor>((ref) => Preprocessor());
final onnxRunnerProvider = Provider<OnnxRunner>((ref) => OnnxRunner.instance);
final calculateRiskUseCaseProvider = Provider<CalculateRiskUseCase>(
  (ref) => CalculateRiskUseCase(
    runner: ref.read(onnxRunnerProvider),
    preprocessor: ref.read(preprocessorProvider),
  ),
);

final mlProvider = AsyncNotifierProvider<MlRiskNotifier, List<RiskResult>>(MlRiskNotifier.new);

class MlRiskNotifier extends AsyncNotifier<List<RiskResult>> {
  @override
  FutureOr<List<RiskResult>> build() => const [];

  Future<List<RiskResult>> evaluate(Checkup checkup) async {
    state = const AsyncLoading();
    final useCase = ref.read(calculateRiskUseCaseProvider);
    final results = await useCase(checkup);
    state = AsyncData(results);
    return results;
  }
}
