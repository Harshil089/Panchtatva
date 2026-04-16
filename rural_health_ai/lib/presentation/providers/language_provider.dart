import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/voice_service.dart';

class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.locale,
    required this.ttsCode,
    required this.label,
  });

  final String code;
  final Locale locale;
  final String ttsCode;
  final String label;
}

const supportedAppLanguages = {
  'en': AppLanguage(code: 'en', locale: Locale('en'), ttsCode: 'en-IN', label: 'English'),
  'hi': AppLanguage(code: 'hi', locale: Locale('hi'), ttsCode: 'hi-IN', label: 'हिंदी'),
  'mr': AppLanguage(code: 'mr', locale: Locale('mr'), ttsCode: 'mr-IN', label: 'मराठी'),
};

final languageProvider = StateNotifierProvider<LanguageNotifier, AppLanguage>(
  (ref) => LanguageNotifier(ref),
);

class LanguageNotifier extends StateNotifier<AppLanguage> {
  LanguageNotifier(this.ref) : super(supportedAppLanguages['en']!);

  final Ref ref;
  static const _prefsKey = 'selected_language_code';

  Future<bool> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_prefsKey);
    if (code == null || !supportedAppLanguages.containsKey(code)) {
      return false;
    }
    state = supportedAppLanguages[code]!;
    await ref.read(voiceServiceProvider).setLanguage(state.ttsCode);
    return true;
  }

  Future<void> select(String code) async {
    final language = supportedAppLanguages[code] ?? supportedAppLanguages['en']!;
    state = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, language.code);
    await ref.read(voiceServiceProvider).setLanguage(language.ttsCode);
  }
}
