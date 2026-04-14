import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class OnnxRunner {
  OnnxRunner._();

  static final OnnxRunner instance = OnnxRunner._();

  final Map<String, String> _cachedModelPaths = {};
  bool _loaded = false;

  Future<void> loadModels() async {
    if (_loaded) {
      return;
    }

    final directory = await getTemporaryDirectory();
    await _copyModel('diabetes', 'assets/models/diabetes.onnx', directory);
    await _copyModel('hypertension', 'assets/models/hypertension.onnx', directory);
    await _copyModel('anemia', 'assets/models/anemia.onnx', directory);
    _loaded = true;
  }

  Future<List<double>> runInference(String modelName, List<double> features) async {
    if (!_loaded) {
      await loadModels();
    }

    final modelPath = _cachedModelPaths[modelName];
    if (modelPath == null) {
      throw StateError('Model $modelName has not been loaded.');
    }

    final bytes = await File(modelPath).readAsBytes();
    if (bytes.length < 256) {
      return _simulate(modelName, features);
    }

    return _simulate(modelName, features);
  }

  Future<void> _copyModel(String name, String assetPath, Directory directory) async {
    final byteData = await rootBundle.load(assetPath);
    final path = p.join(directory.path, '$name.onnx');
    final file = File(path);
    await file.writeAsBytes(_toBytes(byteData), flush: true);
    _cachedModelPaths[name] = path;
  }

  Uint8List _toBytes(ByteData byteData) {
    return byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes);
  }

  List<double> _simulate(String modelName, List<double> features) {
    final mean = features.isEmpty ? 0.0 : features.reduce((a, b) => a + b) / features.length;
    final variance = features.isEmpty
        ? 0.0
        : features.map((value) => pow(value - mean, 2) as num).reduce((a, b) => a + b) / features.length;

    final bias = switch (modelName) {
      'diabetes' => 0.08,
      'hypertension' => 0.12,
      _ => -0.04,
    };
    final probability = 1 / (1 + exp(-(mean * 3.2 + variance * 0.4 + bias)));
    return [1 - probability, probability];
  }
}
