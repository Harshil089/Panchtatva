class OcrExtractedValues {
  const OcrExtractedValues({
    this.glucose,
    this.hemoglobin,
    this.systolicBP,
    this.diastolicBP,
  });

  final double? glucose;
  final double? hemoglobin;
  final double? systolicBP;
  final double? diastolicBP;

  bool get isEmpty => glucose == null && hemoglobin == null && systolicBP == null && diastolicBP == null;
}

class OcrExtractor {
  const OcrExtractor();

  OcrExtractedValues extract(String rawText) {
    final text = rawText.replaceAll('O', '0').replaceAll('l', '1');
    final glucose = _extractSingle(text, RegExp(r'(glucose|blood sugar|fbs|rbs|ppbs)[:\s]+(\d+\.?\d*)', caseSensitive: false), 50, 600);
    final hemoglobin = _extractSingle(text, RegExp(r'(hemoglobin|hb|hgb)[:\s]+(\d+\.?\d*)', caseSensitive: false), 4, 20);
    double? systolic;
    double? diastolic;
    final bpMatch = RegExp(r'(bp|blood pressure).{0,12}?(\d{2,3})\s*/\s*(\d{2,3})', caseSensitive: false).firstMatch(text) ??
        RegExp(r'(\d{2,3})\s*/\s*(\d{2,3})').firstMatch(text);
    if (bpMatch != null) {
      final a = double.tryParse(bpMatch.group(bpMatch.groupCount - 1)!);
      final b = double.tryParse(bpMatch.group(bpMatch.groupCount)!);
      if (a != null && b != null && a >= 60 && a <= 220 && b >= 40 && b <= 160) {
        systolic = a;
        diastolic = b;
      }
    }
    return OcrExtractedValues(
      glucose: glucose,
      hemoglobin: hemoglobin,
      systolicBP: systolic,
      diastolicBP: diastolic,
    );
  }

  double? _extractSingle(String text, RegExp pattern, double min, double max) {
    final match = pattern.firstMatch(text);
    if (match == null) return null;
    final value = double.tryParse(match.group(2)!);
    if (value == null || value < min || value > max) return null;
    return value;
  }
}
