import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/checkup.dart';
import '../../domain/entities/risk_result.dart';

final checkupProvider = StateNotifierProvider<CheckupNotifier, CheckupState>(
  (ref) => CheckupNotifier(),
);

class CheckupState {
  const CheckupState({
    required this.currentStep,
    required this.checkupData,
    required this.isLoading,
    this.error,
  });

  final int currentStep;
  final Checkup checkupData;
  final bool isLoading;
  final String? error;

  CheckupState copyWith({
    int? currentStep,
    Checkup? checkupData,
    bool? isLoading,
    String? error,
  }) {
    return CheckupState(
      currentStep: currentStep ?? this.currentStep,
      checkupData: checkupData ?? this.checkupData,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  factory CheckupState.initial() => CheckupState(
        currentStep: 0,
        checkupData: Checkup.empty(),
        isLoading: false,
      );
}

class CheckupNotifier extends StateNotifier<CheckupState> {
  CheckupNotifier() : super(CheckupState.initial());

  void updateField(String field, dynamic value) {
    final checkup = state.checkupData;

    final updated = switch (field) {
      'age' => checkup.copyWith(age: value as int?),
      'sex' => checkup.copyWith(sex: value as String?),
      'weight' => checkup.copyWith(weight: value as double?),
      'height' => checkup.copyWith(height: value as double?),
      'systolicBP' => checkup.copyWith(systolicBP: value as double?),
      'diastolicBP' => checkup.copyWith(diastolicBP: value as double?),
      'glucose' => checkup.copyWith(glucose: value as double?),
      'hemoglobin' => checkup.copyWith(hemoglobin: value as double?),
      'smokingFreq' => checkup.copyWith(smokingFreq: value as int?),
      'alcoholFreq' => checkup.copyWith(alcoholFreq: value as int?),
      'physicalActivityMins' => checkup.copyWith(physicalActivityMins: value as int?),
      'saltIntake' => checkup.copyWith(saltIntake: value as int?),
      'dietScore' => checkup.copyWith(dietScore: value as int?),
      'fatigue' => checkup.copyWith(fatigue: value as bool?),
      'dizziness' => checkup.copyWith(dizziness: value as bool?),
      'frequentUrination' => checkup.copyWith(frequentUrination: value as bool?),
      'blurredVision' => checkup.copyWith(blurredVision: value as bool?),
      'headaches' => checkup.copyWith(headaches: value as bool?),
      'shortnessOfBreath' => checkup.copyWith(shortnessOfBreath: value as bool?),
      'paleSkin' => checkup.copyWith(paleSkin: value as bool?),
      'swollenFeet' => checkup.copyWith(swollenFeet: value as bool?),
      'isPregnant' => checkup.copyWith(isPregnant: value as bool?),
      'numberOfChildren' => checkup.copyWith(numberOfChildren: value as int?),
      'language' => checkup.copyWith(language: value as String?),
      'memberId' => checkup.copyWith(memberId: value as String?),
      'memberName' => checkup.copyWith(memberName: value as String?),
      'campaignId' => checkup.copyWith(campaignId: value as String?),
      'simulationPlan' => checkup.copyWith(simulationPlan: value as String?),
      _ => checkup,
    };

    state = state.copyWith(checkupData: updated, error: null);
  }

  void nextStep() {
    state = state.copyWith(currentStep: (state.currentStep + 1).clamp(0, 5));
  }

  void prevStep() {
    state = state.copyWith(currentStep: (state.currentStep - 1).clamp(0, 5));
  }

  void resetCheckup() {
    state = CheckupState.initial();
  }

  void setCheckup(Checkup checkup) {
    state = state.copyWith(checkupData: checkup, error: null);
  }

  void setRiskResults(List<RiskResult> results) {
    state = state.copyWith(
      checkupData: state.checkupData.copyWith(
        riskResults: results.map((item) => item.toJson()).toList(),
      ),
    );
  }
}
