import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

final voiceServiceProvider = Provider<VoiceService>((ref) => VoiceService.instance);

class VoiceService {
  VoiceService._() {
    _configureTts();
  }

  static final VoiceService instance = VoiceService._();

  final FlutterTts _tts = FlutterTts();
  final SpeechToText _speechToText = SpeechToText();
  final Queue<_QueuedSpeech> _speechQueue = Queue<_QueuedSpeech>();

  bool _processingSpeechQueue = false;
  bool _isSpeaking = false;
  bool _isListening = false;
  String _languageCode = 'en-IN';

  bool get isSpeaking => _isSpeaking;
  bool get isListening => _isListening;

  Future<void> _configureTts() async {
    await _tts.setPitch(0.9);
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.awaitSpeakCompletion(true);
  }

  Future<void> setLanguage(String langCode) async {
    _languageCode = langCode;
    await _tts.setLanguage(langCode);
  }

  Future<void> speak(String text, {String lang = 'en-IN'}) async {
    final completer = Completer<void>();
    _speechQueue.add(_QueuedSpeech(text: text, languageCode: lang, completer: completer));
    unawaited(_drainQueue());
    return completer.future;
  }

  Future<void> _drainQueue() async {
    if (_processingSpeechQueue) {
      return;
    }

    _processingSpeechQueue = true;
    while (_speechQueue.isNotEmpty) {
      final item = _speechQueue.removeFirst();
      _isSpeaking = true;
      await _tts.setLanguage(item.languageCode);
      await _tts.speak(item.text);
      item.completer.complete();
      _isSpeaking = false;
    }
    _processingSpeechQueue = false;
  }

  Future<void> stop() async {
    _speechQueue.clear();
    _isSpeaking = false;
    _isListening = false;
    await _tts.stop();
    await _speechToText.stop();
  }

  Future<String?> listen({Duration timeout = const Duration(seconds: 8)}) async {
    if (_isListening) {
      return null;
    }

    final available = await _speechToText.initialize();
    if (!available) {
      return null;
    }

    _isListening = true;
    final completer = Completer<String?>();
    String transcript = '';
    Timer? timer;

    void complete(String? value) {
      if (!completer.isCompleted) {
        completer.complete(value?.trim().isEmpty == true ? null : value?.trim());
      }
      timer?.cancel();
      _isListening = false;
    }

    timer = Timer(timeout, () async {
      await _speechToText.stop();
      complete(transcript.isEmpty ? null : transcript);
    });

    await _speechToText.listen(
      localeId: _languageCode,
      listenFor: timeout,
      pauseFor: const Duration(seconds: 2),
      onResult: (result) async {
        transcript = result.recognizedWords;
        if (result.finalResult) {
          await _speechToText.stop();
          complete(transcript);
        }
      },
      onSoundLevelChange: (_) {},
      cancelOnError: true,
      partialResults: true,
      listenMode: ListenMode.confirmation,
    );

    return completer.future;
  }
}

class _QueuedSpeech {
  const _QueuedSpeech({
    required this.text,
    required this.languageCode,
    required this.completer,
  });

  final String text;
  final String languageCode;
  final Completer<void> completer;
}

class VoiceParser {
  VoiceParser._();

  static final Map<String, int> _numberWords = {
    'zero': 0,
    'one': 1,
    'two': 2,
    'three': 3,
    'four': 4,
    'five': 5,
    'six': 6,
    'seven': 7,
    'eight': 8,
    'nine': 9,
    'ten': 10,
    'eleven': 11,
    'twelve': 12,
    'thirteen': 13,
    'fourteen': 14,
    'fifteen': 15,
    'sixteen': 16,
    'seventeen': 17,
    'eighteen': 18,
    'nineteen': 19,
    'twenty': 20,
    'thirty': 30,
    'forty': 40,
    'fifty': 50,
    'sixty': 60,
    'seventy': 70,
    'eighty': 80,
    'ninety': 90,
    'forty-five': 45,
    'sixty-five': 65,
    'पैंतालीस': 45,
    'पैंताळीस': 45,
    'पंचेचाळीस': 45,
    'साठ': 60,
    'पासष्ठ': 65,
    'पैंसठ': 65,
    'एक': 1,
    'दो': 2,
    'तीन': 3,
    'चार': 4,
    'पांच': 5,
    'छह': 6,
    'सात': 7,
    'आठ': 8,
    'नौ': 9,
    'दहा': 10,
    'एकवीस': 21,
    'पन्नास': 50,
  };

  static final Map<String, bool> _yesNoWords = {
    'yes': true,
    'haan': true,
    'ha': true,
    'ho': true,
    'hoy': true,
    'true': true,
    'no': false,
    'nahi': false,
    'nahin': false,
    'na': false,
    'false': false,
  };

  static final Map<String, int> _frequencyWords = {
    'never': 0,
    'none': 0,
    'no': 0,
    'कभी नहीं': 0,
    'कधी नाही': 0,
    'sometimes': 1,
    'occasionally': 1,
    'कभी कभी': 1,
    'कधी कधी': 1,
    'often': 2,
    'frequently': 2,
    'अक्सर': 2,
    'बर्‍याचदा': 2,
    'always': 3,
    'daily': 3,
    'हर दिन': 3,
    'दररोज': 3,
  };

  static int? parseAge(String transcript) {
    final direct = _parseFirstNumber(transcript);
    if (direct != null && direct >= 1 && direct <= 120) {
      return direct;
    }
    return null;
  }

  static bool? parseYesNo(String transcript) {
    final normalized = _normalize(transcript);
    for (final entry in _yesNoWords.entries) {
      if (normalized.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  static double? parseWeight(String transcript) {
    final direct = _parseFirstDouble(transcript);
    if (direct != null && direct >= 20 && direct <= 200) {
      return direct;
    }
    final wordValue = _parseWordNumber(transcript);
    if (wordValue != null && wordValue >= 20 && wordValue <= 200) {
      return wordValue.toDouble();
    }
    return null;
  }

  static double? parseHeight(String transcript) {
    final normalized = _normalize(transcript);

    final cmValue = _parseFirstDouble(normalized);
    if (cmValue != null && normalized.contains('cm')) {
      return cmValue;
    }
    if (cmValue != null && cmValue >= 100 && cmValue <= 220) {
      return cmValue;
    }

    if (normalized.contains('feet') || normalized.contains('foot') || normalized.contains('ft')) {
      final feet = _parseWordNumber(normalized.split(RegExp(r'feet|foot|ft')).first) ?? _parseFirstNumber(normalized);
      final inchesMatch = RegExp(r'(feet|foot|ft)\s+([a-z0-9\- ]+)').firstMatch(normalized);
      final inches = inchesMatch != null ? (_parseWordNumber(inchesMatch.group(2)!) ?? _parseFirstNumber(inchesMatch.group(2)!)) : 0;
      if (feet != null) {
        return (feet * 30.48) + ((inches ?? 0) * 2.54);
      }
    }

    return null;
  }

  static int? parseFrequency(String transcript) {
    final normalized = _normalize(transcript);
    for (final entry in _frequencyWords.entries) {
      if (normalized.contains(entry.key)) {
        return entry.value;
      }
    }
    final number = _parseFirstNumber(normalized);
    if (number != null && number >= 0 && number <= 3) {
      return number;
    }
    return null;
  }

  static int? _parseWordNumber(String transcript) {
    final normalized = _normalize(transcript).replaceAll('-', ' ');
    if (_numberWords.containsKey(normalized)) {
      return _numberWords[normalized];
    }

    var total = 0;
    var matched = false;
    for (final token in normalized.split(RegExp(r'\s+'))) {
      final value = _numberWords[token];
      if (value != null) {
        total += value;
        matched = true;
      }
    }
    return matched ? total : null;
  }

  static int? _parseFirstNumber(String transcript) {
    final match = RegExp(r'(\d{1,3})').firstMatch(transcript);
    if (match == null) {
      return _parseWordNumber(transcript);
    }
    return int.tryParse(match.group(1)!);
  }

  static double? _parseFirstDouble(String transcript) {
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(transcript);
    if (match == null) {
      final wordNumber = _parseWordNumber(transcript);
      return wordNumber?.toDouble();
    }
    return double.tryParse(match.group(1)!);
  }

  static String _normalize(String text) {
    return text.toLowerCase().replaceAll(',', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
