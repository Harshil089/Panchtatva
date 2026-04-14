class Validators {
  Validators._();

  static String? requiredNumber(num? value, String label) {
    if (value == null) {
      return '$label is required';
    }
    return null;
  }

  static bool isCompleteForRisk({
    required int? age,
    required String? sex,
    required double? systolicBP,
    required double? diastolicBP,
    required double? hemoglobin,
  }) {
    return age != null &&
        sex != null &&
        sex.isNotEmpty &&
        systolicBP != null &&
        diastolicBP != null &&
        hemoglobin != null;
  }
}
