import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../core/platform/platform_channels.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = p.join(directory.path, 'rural_health_ai.db');
    final deviceId = await _resolveDeviceId();
    final key = _hashKey('rural_health_ai::$deviceId');

    return openDatabase(
      path,
      password: key,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE households (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            village TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE checkups (
            id TEXT PRIMARY KEY,
            timestamp TEXT NOT NULL,
            householdId TEXT NOT NULL,
            age INTEGER,
            sex TEXT,
            weight REAL,
            height REAL,
            systolicBP REAL,
            diastolicBP REAL,
            glucose REAL,
            hemoglobin REAL,
            smokingFreq INTEGER,
            alcoholFreq INTEGER,
            physicalActivityMins INTEGER,
            saltIntake INTEGER,
            dietScore INTEGER,
            fatigue INTEGER,
            dizziness INTEGER,
            frequentUrination INTEGER,
            blurredVision INTEGER,
            headaches INTEGER,
            shortnessOfBreath INTEGER,
            paleSkin INTEGER,
            swollenFeet INTEGER,
            isPregnant INTEGER,
            numberOfChildren INTEGER,
            language TEXT,
            inferred_fields TEXT,
            risk_results TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE checkups ADD COLUMN inferred_fields TEXT');
        }
      },
    );
  }

  Future<String> _resolveDeviceId() async {
    try {
      final value = await PlatformChannels.deviceInfo.invokeMethod<String>('getDeviceId');
      if (value != null && value.isNotEmpty) {
        return value;
      }
    } catch (_) {}

    final docs = await getApplicationDocumentsDirectory();
    return '${docs.path}-${DateTime.now().timeZoneName}';
  }

  String _hashKey(String input) {
    final codeUnits = utf8.encode(input);
    var hash = 2166136261;
    for (final byte in codeUnits) {
      hash ^= byte;
      hash = (hash * 16777619) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(32, '0');
  }
}
