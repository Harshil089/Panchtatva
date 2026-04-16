import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/risk_result.dart';

class HealthTip {
  const HealthTip({
    required this.id,
    required this.disease,
    required this.language,
    required this.text,
  });

  final String id;
  final String disease;
  final String language;
  final String text;

  factory HealthTip.fromJson(Map<String, dynamic> json) => HealthTip(
        id: json['id'] as String,
        disease: json['disease'] as String,
        language: json['language'] as String,
        text: json['text'] as String,
      );
}

class EducationService {
  EducationService._();

  static final EducationService instance = EducationService._();
  List<HealthTip> _tips = const [];

  Future<void> initialize() async {
    if (_tips.isNotEmpty) {
      return;
    }
    final raw = await rootBundle.loadString('assets/education_tips.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _tips = decoded.map((item) => HealthTip.fromJson(Map<String, dynamic>.from(item as Map))).toList();
  }

  Future<HealthTip?> getRelevantTip(List<RiskResult> results, String language) async {
    await initialize();
    if (results.isEmpty) {
      return null;
    }
    final prefs = await SharedPreferences.getInstance();
    final highest = [...results]..sort((a, b) => b.probability.compareTo(a.probability));
    final disease = highest.first.disease.toLowerCase();
    final recent = prefs.getStringList('recent_tip_ids') ?? const [];
    final candidates = _tips.where((tip) => tip.disease == disease && (tip.language == language || tip.language == 'en') && !recent.contains(tip.id)).toList();
    if (candidates.isEmpty) {
      return _tips.where((tip) => tip.disease == disease).cast<HealthTip?>().firstOrNull;
    }
    final selected = candidates.first;
    await prefs.setStringList('recent_tip_ids', [...recent.take(6), selected.id]);
    return selected;
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
