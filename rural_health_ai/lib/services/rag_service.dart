import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/health_snippet.dart';

final ragServiceProvider = Provider<RagService>((ref) => RagService.instance);

class RagService {
  RagService._();

  static final RagService instance = RagService._();

  final List<HealthSnippet> _snippets = [];
  final List<Map<String, double>> _tfidfVectors = [];
  final Map<String, double> _idf = {};
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    final raw = await rootBundle.loadString('assets/knowledge_base/health_snippets.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _snippets
      ..clear()
      ..addAll(decoded.map((item) => HealthSnippet.fromJson(Map<String, dynamic>.from(item as Map))));

    final documentTerms = _snippets.map((snippet) => _termFrequency(_tokensForSnippet(snippet))).toList();
    final docCount = max(1, documentTerms.length);
    final documentFrequency = <String, int>{};

    for (final tf in documentTerms) {
      for (final term in tf.keys) {
        documentFrequency.update(term, (value) => value + 1, ifAbsent: () => 1);
      }
    }

    _idf
      ..clear()
      ..addEntries(documentFrequency.entries.map((entry) {
        final value = log((1 + docCount) / (1 + entry.value)) + 1;
        return MapEntry(entry.key, value);
      }));

    _tfidfVectors
      ..clear()
      ..addAll(documentTerms.map(_applyIdf));

    _initialized = true;
  }

  List<HealthSnippet> retrieve(String query, {String disease = '', int topK = 3}) {
    if (!_initialized || query.trim().isEmpty) {
      return const [];
    }

    final normalizedDisease = disease.trim().toLowerCase();
    final queryVector = _applyIdf(_termFrequency(_tokenize(query)));
    final scored = <({HealthSnippet snippet, double score})>[];

    for (var i = 0; i < _snippets.length; i++) {
      final snippet = _snippets[i];
      if (normalizedDisease.isNotEmpty && snippet.disease.toLowerCase() != normalizedDisease) {
        continue;
      }
      final score = _cosineSimilarity(queryVector, _tfidfVectors[i]);
      if (score > 0) {
        scored.add((snippet: snippet, score: score));
      }
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(topK).map((item) => item.snippet).toList();
  }

  String buildContext(List<HealthSnippet> snippets) {
    return snippets.map((snippet) => '- ${snippet.text}').join('\n');
  }

  List<String> _tokensForSnippet(HealthSnippet snippet) {
    return _tokenize('${snippet.disease} ${snippet.topic} ${snippet.text} ${snippet.keywords.join(' ')}');
  }

  List<String> _tokenize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\u0900-\u097F\u0A80-\u0AFF\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();
  }

  Map<String, double> _termFrequency(List<String> tokens) {
    final counts = <String, double>{};
    if (tokens.isEmpty) {
      return counts;
    }
    for (final token in tokens) {
      counts.update(token, (value) => value + 1, ifAbsent: () => 1);
    }
    return counts.map((key, value) => MapEntry(key, value / tokens.length));
  }

  Map<String, double> _applyIdf(Map<String, double> tf) {
    return tf.map((key, value) => MapEntry(key, value * (_idf[key] ?? 1.0)));
  }

  double _cosineSimilarity(Map<String, double> a, Map<String, double> b) {
    if (a.isEmpty || b.isEmpty) {
      return 0;
    }
    var dot = 0.0;
    var magA = 0.0;
    var magB = 0.0;

    for (final entry in a.entries) {
      dot += entry.value * (b[entry.key] ?? 0);
      magA += entry.value * entry.value;
    }
    for (final value in b.values) {
      magB += value * value;
    }

    if (magA == 0 || magB == 0) {
      return 0;
    }
    return dot / (sqrt(magA) * sqrt(magB));
  }
}
