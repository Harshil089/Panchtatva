import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ModelUpdateInfo {
  const ModelUpdateInfo({
    required this.zipPath,
    required this.version,
    required this.improvements,
  });

  final String zipPath;
  final String version;
  final String improvements;
}

class ModelUpdateService {
  ModelUpdateService._();

  static final ModelUpdateService instance = ModelUpdateService._();

  Future<List<ModelUpdateInfo>> checkForLocalUpdates() async {
    final dirs = <Directory?>[
      await getApplicationDocumentsDirectory(),
      await getExternalStorageDirectory(),
    ];
    final matches = <ModelUpdateInfo>[];
    for (final dir in dirs.whereType<Directory>()) {
      if (!await dir.exists()) continue;
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is File && p.basename(entity.path).startsWith('rural_health_update_v') && entity.path.endsWith('.zip')) {
          final info = await _inspectZip(entity.path);
          if (info != null) {
            matches.add(info);
          }
        }
      }
    }
    return matches;
  }

  Future<ModelUpdateInfo?> _inspectZip(String zipPath) async {
    try {
      final bytes = File(zipPath).readAsBytesSync();
      final archive = ZipDecoder().decodeBytes(bytes);
      final manifestFile = archive.files.firstWhere((file) => file.name.endsWith('manifest.json'));
      final content = String.fromCharCodes(manifestFile.content as List<int>);
      final manifest = content.isNotEmpty ? (const JsonDecoder().convert(content) as Map<String, dynamic>) : const <String, dynamic>{};
      return ModelUpdateInfo(
        zipPath: zipPath,
        version: manifest['version']?.toString() ?? '1.0.0',
        improvements: manifest['improvements']?.toString() ?? 'Model refresh available',
      );
    } catch (_) {
      return null;
    }
  }

  Future<bool> applyUpdate(String zipPath) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final extractDir = Directory(p.join(tempDir.path, 'model_update_unpack'));
      if (await extractDir.exists()) {
        await extractDir.delete(recursive: true);
      }
      await extractDir.create(recursive: true);
      extractFileToDisk(zipPath, extractDir.path);
      final manifestFile = File(p.join(extractDir.path, 'manifest.json'));
      if (!await manifestFile.exists()) {
        return false;
      }
      final manifest = const JsonDecoder().convert(await manifestFile.readAsString()) as Map<String, dynamic>;
      final prefs = await SharedPreferences.getInstance();
      final current = prefs.getString('model_version') ?? '1.0.0';
      final next = manifest['version']?.toString() ?? current;
      if (_compareVersion(next, current) <= 0) {
        return false;
      }

      final hasSupportedPayload = [
        'diabetes.onnx',
        'hypertension.onnx',
        'anemia.onnx',
        'health_snippets.json',
      ].any((name) => File(p.join(extractDir.path, name)).existsSync());
      if (!hasSupportedPayload) {
        return false;
      }

      final appDir = await getApplicationSupportDirectory();
      final modelDir = Directory(p.join(appDir.path, 'updates'));
      await modelDir.create(recursive: true);
      for (final file in ['diabetes.onnx', 'hypertension.onnx', 'anemia.onnx', 'health_snippets.json']) {
        final found = File(p.join(extractDir.path, file));
        if (await found.exists()) {
          await found.copy(p.join(modelDir.path, file));
        }
      }
      await prefs.setString('model_version', next);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String> get currentModelVersion async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('model_version') ?? '1.0.0';
  }

  int _compareVersion(String a, String b) {
    final pa = a.split('.').map(int.parse).toList();
    final pb = b.split('.').map(int.parse).toList();
    for (var i = 0; i < 3; i++) {
      final av = i < pa.length ? pa[i] : 0;
      final bv = i < pb.length ? pb[i] : 0;
      if (av != bv) return av.compareTo(bv);
    }
    return 0;
  }
}
