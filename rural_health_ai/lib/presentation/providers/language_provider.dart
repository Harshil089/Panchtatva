import 'package:flutter_riverpod/flutter_riverpod.dart';

final languageProvider = StateNotifierProvider<LanguageNotifier, String>(
  (ref) => LanguageNotifier(),
);

class LanguageNotifier extends StateNotifier<String> {
  LanguageNotifier() : super('English');

  void select(String language) {
    state = language;
  }

  String get welcomeGreeting => switch (state) {
        'Hindi' => 'नमस्ते, आइए आज का स्वास्थ्य जाँच शुरू करें',
        'Gujarati' => 'નમસ્તે, આજે આરોગ્ય તપાસ શરૂ કરીએ',
        _ => 'Welcome back, let us begin today’s health review',
      };
}
