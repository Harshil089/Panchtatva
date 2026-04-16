import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/checkup.dart';
import '../../domain/entities/risk_result.dart';
import '../../domain/usecases/calculate_risk_usecase.dart';
import '../../ml/imputer.dart';
import 'ml_provider.dart';

class SimulationParams {
  const SimulationParams({
    required this.weightDeltaKg,
    required this.activityMinsPerDay,
    required this.saltIntake,
    required this.dietScore,
    required this.smokingFreq,
    required this.glucoseDeltaPercent,
  });

  final double weightDeltaKg;
  final int activityMinsPerDay;
  final int saltIntake;
  final int dietScore;
  final int smokingFreq;
  final double glucoseDeltaPercent;

  factory SimulationParams.fromCheckup(Checkup c) => SimulationParams(
        weightDeltaKg: 0,
        activityMinsPerDay: ((c.physicalActivityMins ?? 0) / 7).round(),
        saltIntake: c.saltIntake ?? 1,
        dietScore: c.dietScore ?? 5,
        smokingFreq: c.smokingFreq ?? 0,
        glucoseDeltaPercent: 0,
      );

  SimulationParams healthiest(Checkup c) => SimulationParams(
        weightDeltaKg: -20,
        activityMinsPerDay: 120,
        saltIntake: 0,
        dietScore: 10,
        smokingFreq: 0,
        glucoseDeltaPercent: -40,
      );
}

final simulationProvider = AsyncNotifierProvider<SimulationNotifier, List<RiskResult>>(SimulationNotifier.new);

class SimulationNotifier extends AsyncNotifier<List<RiskResult>> {
  Timer? _debounce;
  final Imputer _imputer = const Imputer();

  @override
  FutureOr<List<RiskResult>> build() => const [];

  Future<void> simulate(Checkup base, SimulationParams params) async {
    _debounce?.cancel();
    final completer = Completer<void>();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      state = const AsyncLoading();
      final adjusted = _apply(base, params);
      final useCase = ref.read(calculateRiskUseCaseProvider);
      final results = await useCase(_imputer.inferMissing(adjusted));
      state = AsyncData(results);
      completer.complete();
    });
    return completer.future;
  }

  Checkup _apply(Checkup c, SimulationParams p) {
    final currentWeight = c.weight ?? 60;
    final managedGlucose = c.glucose != null ? c.glucose! * (1 + p.glucoseDeltaPercent / 100) : c.glucose;
    return c.copyWith(
      weight: (currentWeight + p.weightDeltaKg).clamp(25.0, 180.0),
      physicalActivityMins: p.activityMinsPerDay * 7,
      saltIntake: p.saltIntake,
      dietScore: p.dietScore,
      smokingFreq: p.smokingFreq,
      glucose: managedGlucose,
    );
  }
}
